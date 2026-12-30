# Units across files

A unit of measure is declared in one file and used in others, in the same crate or another
one (#530). The parser reads a file's units from its own tokens
([`unit`](../../voltaic-parser/vlt/unit.vlt.md)), and a unit's type and arithmetic are Rust
items its declaring file writes ([doc 104](<../../../docs/104 - 106 - Units of Measure.md>)),
so three facts cross the boundary through the sidecar: each public unit with its dimension,
and every dimension the declaring file declares a type for.

The rule that keeps the Rust coherent is that **a dimension's type and its operators are
declared once, by the file whose units it is made of**. A file importing units writes none
of them: it imports the types it names, and uses the arithmetic the declaring file wrote. So
two importers can never both write `impl Div<S<T>> for M<T>`, and an importer in another
crate never writes an implementation of a foreign trait between two foreign types, which the
orphan rule refuses. The cost is that a dimension the declaring file never wrote has no
type: an importer that measures one is refused, with the help to declare it there, as
`pub unit mps = m/s`. A file may declare units of its own beside imported ones, and a
dimension made of both is refused for the same reason.

A `UnitHome` is one module units are imported from: its path and span of the import, the
base indices its units take in the importing file, the dimensions it declares and the units
imported from it. `UnitHomes` is all of them, with the seeds the parser starts from.

```voltaic
import voltaic_ast.{Dimension, Item, Power, Program, Span, Visibility}
import voltaic_diag.Code

import crate.annotate.Unresolved

@derive Debug Clone Default
pub data UnitHome
  pub origin   String
  pub span     Span
  pub first    usize
  pub next     usize
  pub declared (Vec Dimension)
  pub units    (Vec String)

  pub holds : &Self -> &Dimension -> bool
  holds dimension = dimension.powers.iter!.all (p -> first <= p.base and p.base < next)

@derive Debug Clone Default
pub data UnitHomes
  pub seeds (Vec (String, Dimension))
  pub homes (Vec UnitHome)
  pub local usize

  pub is_local : &Self -> &Dimension -> bool
  is_local dimension = dimension.powers.iter!.all (p -> p.base >= local)
```

`encode` writes a dimension as its powers, `base:name:exponent` separated by spaces, and
`decode` reads one back with its bases moved up by `offset`. `unit_lines` is what a file
publishes: a `|: unit m 0:m:1` line per public unit and a `|: dimension 0:m:1 1:s:-1` line
per dimension it declares a type for, both counting only its own units, numbered from zero.

```voltaic
pub encode : &Dimension -> usize -> String
encode dimension below =
  shown : Vec String = (dimension.powers.iter!.map (p -> format "{(p.base - below)}:{p.name}:{p.exponent}")).collect!
  shown.join " "

decode : &str -> usize -> Option Dimension
decode text offset = 'done
  powers : Vec Power = Vec.new!
  it = text.split_whitespace!
  loop
    Some word = it.next! else break
    parts : Vec (&str) = (word.split ':').collect!
    | parts.len! != 3 =
      break 'done None
    base : Result usize std.num.ParseIntError   = parts[0].parse!
    exponent : Result i32 std.num.ParseIntError = parts[2].parse!
    Ok at = base else break 'done None
    Ok raised = exponent else break 'done None
    powers.push (Power base: (at + offset) name: parts[1].to_string! exponent: raised)
  Some $ Dimension powers: powers

pub unit_lines : &Program -> &std.path.Path -> String
unit_lines program from =
  homes = unit_homes from $ (import_paths program).as_slice!
  own_lines program $ homes

own_lines : &Program -> &UnitHomes -> String
own_lines program homes =
  out = String.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.UnitDecl decl and decl.visibility != Visibility.Private and homes.is_local (&decl.dimension) = out.push_str (&format "|: unit {decl.name.text} {(encode (&decl.dimension) homes.local)}\n")
  each = program.units.iter!
  loop
    Some dimension = each.next! else break
    | homes.is_local dimension = out.push_str (&format "|: dimension {(encode dimension homes.local)}\n")
  out
```

`import_paths` lists the full path of every name a program imports, and `import_lines` the
same from a file's text, which is what the parser needs before there is a program.
`listed` reads one import's path, either spelling, `::` or `.`.

```voltaic
pub(crate) import_paths : &Program -> Vec (String, Span)
import_paths program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      each = (listed $ &decl.path).into_iter!
      loop
        Some one = each.next! else break
        found.push (one, decl.span)
  found

import_lines : &str -> Vec (String, Span)
import_lines text =
  found = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    bare = (line.strip_prefix "pub ").unwrap_or line
    | bare.strip_prefix "import " is Some rest =
      each = (listed rest).into_iter!
      loop
        Some one = each.next! else break
        found.push (one, (0, 0))
  found

listed : &str -> Vec String
listed written =
  path = written.trim!.replace '.' "::"
  | path.split_once '{' is Some open =
    head  = open.0.trim_end_matches "::"
    inner = open.1.trim_end!.trim_end_matches '}'
    ((inner.split ',').filter_map (n -> leaf head n)).collect!
  | _                                = (leaf "" $ &path).into_iter!.collect!

leaf : &str -> &str -> Option String
leaf head written =
  name = (written.split " as ").next!.trim!
  | name.is_empty! or name == "*" = None
  | head.is_empty!                = Some name.to_string!
  | _                             = Some $ format "{head}::{name}"
```

`unit_homes` follows each imported name to the sidecar of the module it comes from, as
[`resolve`](resolve.vlt.md)'s `home_sidecar` finds it, and keeps the modules that publish
a unit the file imports. Each home's bases are moved past the homes before it, so units of
two files never share an index. `published_units` reads a home's lines, from the source
beside its sidecar when the sidecar publishes no unit: `voltaic gen` refreshes the sidecars
one file at a time, so an importer's may be built before its home's is written.

```voltaic
pub unit_homes : &std.path.Path -> &[(String, Span)] -> UnitHomes
unit_homes from paths =
  mut found = UnitHomes.default!
  modules : Vec (String, Span) = Vec.new!
  it = paths.iter!
  loop
    Some pair = it.next! else break
    | pair.0.rsplit_once "::" is Some split and not modules.iter!.any (m -> m.0 == split.0) = modules.push (split.0.to_string!, pair.1)
  each = modules.into_iter!
  loop
    Some module_at = each.next! else break
    mut named : Vec String = Vec.new!
    every = paths.iter!
    loop
      Some pair = every.next! else break
      | pair.0.rsplit_once "::" is Some split and split.0 == module_at.0 = named.push split.1.to_string!
    | crate.resolve.home_sidecar from (&module_at.0) is Some sidecar =
      text = published_units $ &sidecar
      read_home found (&text) module_at named.as_slice!
  found

published_units : &std.path.PathBuf -> String
published_units sidecar =
  | (std.fs.read_to_string sidecar).ok! is Some text and text.contains "\n|: unit " = text
  | _                                                                               =
    source = sidecar.with_extension ""
    | std.fs.read_to_string (&source) is Ok raw =
      | voltaic_parser.parse_source (&crate.literate.voltaic_text (&source) raw) is Ok program = own_lines (&program) $ &UnitHomes.default!
      | _                                                                                      = String.new!
    | _                                         = String.new!

read_home : &mut UnitHomes -> &str -> (String, Span) -> &[String] -> ()
read_home found text module_at named =
  offset = found.local
  mut home = UnitHome
    origin: module_at.0
    span: module_at.1
    first: offset
    next: offset
    declared: Vec.new!
    units: Vec.new!
  seeds : Vec (String, Dimension) = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.strip_prefix "|: unit " is Some rest and rest.split_once ' ' is Some pair and decode pair.1 offset is Some dimension =
      widen home $ &dimension
      | named.iter!.any (n -> n == pair.0) =
        home.units.push pair.0.to_string!
        seeds.push (pair.0.to_string!, dimension)
    | line.strip_prefix "|: dimension " is Some rest and decode rest offset is Some dimension                                   =
      widen home $ &dimension
      home.declared.push dimension
    | _                                                                                                                         = ()
  | seeds.is_empty! = ()
  | _               =
    found.local = home.next
    found.seeds.extend seeds
    found.homes.push home
    ()

widen : &mut UnitHome -> &Dimension -> ()
widen home dimension =
  it = dimension.powers.iter!
  loop
    Some power = it.next! else break
    home.next = home.next.max $ power.base + 1
```

`seeds_for` is what [`edition`](edition.vlt.md)'s `parse_at` hands the parser.
`settle_units` runs before analysis: it refuses a dimension no file declares, adds the
dimensions each home declares to the program's, so Lattice can type their arithmetic, and
rewrites each import of a unit into the types of the home's dimensions this file uses.
`strip_units` runs after analysis and leaves the program only the dimensions it declares, so
the emitter writes none of the imported ones.

```voltaic
pub seeds_for : &std.path.Path -> &str -> Vec (String, Dimension)
seeds_for from text = (unit_homes from $ (import_lines text).as_slice!).seeds

pub(crate) settle_units : &mut Program -> &std.path.Path -> (UnitHomes, Vec Unresolved)
settle_units program from =
  homes = unit_homes from $ (import_paths program).as_slice!
  refused : Vec Unresolved = Vec.new!
  | homes.homes.is_empty! = (homes, refused)
  | _                     =
    it = program.units.iter!
    loop
      Some dimension = it.next! else break
      | not homes.is_local dimension and not homes.homes.iter!.any (h -> h.declared.contains dimension) = refused.push (undeclared homes dimension)
    | not refused.is_empty! = (homes, refused)
    | _                     =
      used = program.units.clone!
      each = homes.homes.iter!
      loop
        Some home = each.next! else break
        every = home.declared.iter!
        loop
          Some dimension = every.next! else break
          | not program.units.contains dimension = program.units.push dimension.clone!
      walk = program.items.iter_mut!
      loop
        Some item = walk.next! else break
        | item is Item.Import decl = retarget decl homes used.as_slice!
      (homes, refused)

pub(crate) strip_units : &mut Program -> &UnitHomes -> ()
strip_units program homes =
  | not homes.homes.is_empty! = program.units.retain (d -> homes.is_local d)

undeclared : &UnitHomes -> &Dimension -> Unresolved
undeclared homes dimension =
  home = homes.homes.iter!.find (h -> h.holds dimension)
  shown =
    | home is Some one = format "`{dimension.rust_name!}` is measured here, and `{one.origin}`, which declares its units, does not declare its type"
    | _                = format "`{dimension.rust_name!}` is measured here, and it combines units of more than one file, so no file declares its type"
  Unresolved
    name: "a unit's type and its arithmetic are declared once, in the file that declares the units it is made of, for each dimension that file uses. Declare it there, as `pub unit mps = m/s`, or keep the arithmetic in that file (#530).".to_string!
    shown: shown
    span: home.map_or (0, 0) (h -> h.span)
    code: Code.UnitShape
    related: Vec.new!

retarget : &mut voltaic_ast.ImportDecl -> &UnitHomes -> &[Dimension] -> ()
retarget decl homes used =
  paths = listed $ &decl.path
  | homes.homes.iter!.find (h -> paths.iter!.any (p -> (p.rsplit_once "::").is_some_and (s -> s.0 == h.origin and h.units.iter!.any (u -> u == s.1)))) is Some home =
    names : Vec String = Vec.new!
    it = paths.iter!
    loop
      Some path = it.next! else break
      | path.rsplit_once "::" is Some split and not home.units.iter!.any (u -> u == split.1) = names.push split.1.to_string!
    each = used.iter!
    loop
      Some dimension = each.next! else break
      | home.holds dimension and not names.contains (&dimension.rust_name!) = names.push dimension.rust_name!
    decl.path =
      | names.len! == 1 = format "{home.origin}::{names[0]}"
      | _               = format "{home.origin}::{{{(names.join ", ")}}}"
    ()
  | _                                                                                                                                                               = ()
```
