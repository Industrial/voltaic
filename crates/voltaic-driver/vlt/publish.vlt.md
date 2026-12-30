# Templates across files

A function over a class with a type-constructor parameter is a template: it is copied
at each instantiation and never emitted itself, so a file that imports one needs its
source, not its signature. This module publishes templates in the sidecar and brings
them into the importing program. [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design.

`Imported` is what one program gains: the items to add, the imported names that are
erased from the Rust, any refusals, and the text of it all for the cache key.

```voltaic
import voltaic_ast.{Span, TriviaKind}

import crate.literate.voltaic_text

@derive Debug Clone
pub data Imported
  pub items   (Vec Item)
  pub erased  (Vec String)
  pub refused (Vec Unresolved)
  pub text    String
```

`published_source` returns the source text of every item a file publishes, each with
the attributes written above it. A file with no class over a type constructor
publishes nothing. `published_source_with` also counts the classes over a type
constructor that the file imports, `extra`, so an instance of one written in this file,
away from its class, is published too: an instance may live in any file (#530, the
owner's ruling of 2026-12-28 that lifts *an instance sits in its class's file*).
`kinded_of` lists those classes among the items an import brings in.

```voltaic
pub published_source : &Program -> &str -> String
published_source program source = published_source_with program source $ &[]

pub published_source_with : &Program -> &str -> &[String] -> String
published_source_with program source extra =
  mut kinded = crate.lowering.kinded_classes program
  each = extra.iter!
  loop
    Some named = each.next! else break
    | not kinded.contains named = kinded.push named.clone!
  | kinded.is_empty! = String.new!
  | _                =
    out = String.new!
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | published item $ kinded.as_slice! =
        it1 = (voltaic_ast.leading item).into_iter!
        loop
          Some t = it1.next! else break
          | t.kind == TriviaKind.Attribute and t.span.1 <= item.span!.0 =
            out.push_str (slice source t.span)
            out.push '\n'
        out.push_str (slice source $ item.span!)
        out.push_str "\n\n"
    out

kinded_of : &[Item] -> Vec String
kinded_of items =
  found = Vec.new!
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Class declared and voltaic_lattice.is_higher_kinded declared = found.push declared.name.text.clone!
  found
```

`sidecar_text` appends that source to a rendered sidecar, one `|`-prefixed line per
line of source, followed by a record of the names the templates use from outside
themselves, then the marker fields of each public state-indexed type
(`crate.typestate.marker_lines`), the opening of each public function over an open
record (`crate.open_record.opening_lines`) and the file's public units and the dimensions
it declares types for (`crate.units.unit_lines`). The file is parsed knowing the units it
imports, as it is when it is generated.

```voltaic
pub sidecar_text : String -> &Path -> String
sidecar_text rendered input =
  | std.fs.read_to_string input is Ok raw =
    source = voltaic_text input raw
    | crate.edition.parse_at_accepting input (&source) is Ok program =
      extra = kinded_of (import_templates (&program) input).items.as_slice!
      text  = published_source_with (&program) (&source) $ extra.as_slice!
      out   = rendered
      it = text.trim_end!.lines!
      loop
        Some line = it.next! else break
        out.push '|'
        | not line.is_empty! =
          out.push ' '
          out.push_str line
        out.push '\n'
      kinded    = crate.lowering.kinded_classes $ &program
      templates = templates_of (&program) $ kinded.as_slice!
      it1 = (escapes (&program) kinded.as_slice! $ templates.as_slice!).into_iter!
      loop
        Some pair = it1.next! else break
        out.push_str (&format "|! {pair.0} names {pair.1}\n")
      markers = crate.typestate.marker_lines (&program)
      out.push_str (&markers)
      opened = crate.open_record.opening_lines (&program)
      out.push_str (&opened)
      units = crate.units.unit_lines (&program) input
      out.push_str (&units)
      out
    | _                                                              = rendered
  | _                                     = rendered
```

`read_published` is the reverse: it reads the source and those names out of a sidecar.

```voltaic
read_published : &str -> (String, Vec (String, String))
read_published text =
  source  = String.new!
  escaped = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.strip_prefix "|! " is Some record =
      mut words = record.split_whitespace!
      template  = words.next!.unwrap_or ""
      verb      = words.next!.unwrap_or ""
      name      = words.next!.unwrap_or ""
      | verb == "names" and not name.is_empty! = escaped.push (template.to_string!, name.to_string!)
      ()
    | _                                      =
      | line == "|"                         = source.push '\n'
      | line.strip_prefix "| " is Some kept =
        source.push_str kept
        source.push '\n'
  (source, escaped)

published : &Item -> &[String] -> bool
published item kinded =
  | item is Item.Fn f                       = f.visibility != Visibility.Private and crate.lowering.erased item kinded
  | item is Item.Class _ or Item.Instance _ = crate.lowering.erased item kinded
  | _                                       = false

slice : &str -> Span -> &str
slice source at =
  end   = at.1.min source.len!
  start = at.0.min end
  text  = source[start..end].trim_end!
  | text.find "\n#[" is Some cut = text[0..cut].trim_end!
  | text.find "\n#[" is None     = text
```

`import_templates` follows each import to the file that declares it, a sibling for
`crate::` paths and an upstream crate otherwise, a workspace crate or a dependency's
package ([`packages`](packages.vlt.md)), and collects the published items the import
reaches. It reaches every home first, so that a class over a type constructor declared in
one home is known while another home is read: an instance of it published from a file
other than its class's is reached by importing the class's name from that file,
`import up::result_monad::Monad`, and the import is erased like the template's.

```voltaic
pub import_templates : &Program -> &Path -> Imported
import_templates program from =
  mut found = Imported items: Vec.new! erased: Vec.new! refused: Vec.new! text: String.new!
  root = crate_root from
  offset = end_of program
  own_kinded = crate.lowering.kinded_classes program
  own_instances = crate.lowering.declared_instances program
  mut kinded = own_kinded.clone!
  homes : Vec (Span, String, Home) = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      reached =
        | decl.path.starts_with "crate::" = root.as_ref!.and_then (at -> sibling_home at $ &decl.path)
        | _                               = upstream_home from $ &decl.path
      | reached is Some found_home =
        each = (crate.lowering.kinded_classes $ &found_home.program).into_iter!
        loop
          Some named = each.next! else break
          | not kinded.contains (&named) = kinded.push named
        homes.push (decl.span, decl.path.clone!, found_home)
  | kinded.is_empty! = found
  | _                =
    it3 = homes.into_iter!
    loop
      Some reached = it3.next! else break
      span = reached.0
      path = reached.1
      found_home = reached.2
      source = found_home.source
      home = found_home.program
      templates = templates_of (&home) $ kinded.as_slice!
      wanted : Vec String = (found_home.names.iter!.filter (n -> templates.contains n or kinded.contains n)).cloned!.collect!
      | wanted.is_empty!                                                        = ()
      | found_home.escaped.iter!.find (e -> wanted.contains (&e.0)) is Some bad =
        found.refused.push (Unresolved
          name: bad.0.clone!
          shown: format "`{bad.0}` is a template in `{(home_path $ &path)}`, and it names `{bad.1}`, which is defined beside it and not published with it, so its copy here could call a different `{bad.1}` or none"
          span: span
          code: Code.TemplateEscape
          related: Vec.new!)
        ()
      | _                                                                       =
        mut text = String.new!
        it1 = home.items.iter!
        loop
          Some one = it1.next! else break
          | not published one kinded.as_slice! = ()
          | _                                  =
            | one is Item.Class c and own_kinded.contains (&c.name.text) = ()
            | _                                                          =
              | one is Item.Instance i and i.r#class.as_ref!.is_some_and (named -> own_instances.iter!.any (d -> d.0 == named.head.text and d.1 == i.target.head.text)) = ()
              | _                                                                                                                                                       =
                it2 = (voltaic_ast.leading one).into_iter!
                loop
                  Some t = it2.next! else break
                  | t.kind == TriviaKind.Attribute and t.span.1 <= one.span!.0 =
                    text.push_str (slice (&source) t.span)
                    text.push '\n'
                whole = one.span!
                text.push_str (slice (&source) whole)
                text.push_str "\n\n"
        blank  = "\n".repeat offset
        padded = format "{blank}{text}"
        | (voltaic_parser.parse_source $ &padded) is Ok parsed =
          offset = padded.len! + 1
          found.text.push_str (&text)
          found.erased.extend (wanted.iter!.cloned!)
          found.items.extend parsed.items
    found
```

`inject` adds the imported items to the program and removes the erased names from each
import, dropping an import that is left empty.

```voltaic
pub inject : &mut Program -> &Path -> Vec Unresolved
inject program from =
  imported = import_templates program from
  | imported.items.is_empty! = imported.refused
  | _                        =
    items = std.mem.take $ &mut program.items
    it = items.into_iter!
    loop
      Some item = it.next! else break
      | item is Item.Import decl =
        | pruned decl imported.erased.as_slice! is Some kept = program.items.push (Item.Import kept)
      | item is other            = program.items.push other
    program.items.extend imported.items
    imported.refused

pruned : ImportDecl -> &[String] -> Option ImportDecl
pruned decl erased =
  path = decl.path.clone!
  | path.rsplit_once "::" is Some split =
    names             = names_in split.1
    kept : Vec String = (names.iter!.filter (n -> not erased.contains n)).cloned!.collect!
    | kept.len! == names.len! = Some decl
    | kept.is_empty!          = None
    | _                       =
      changed = decl
      changed.path =
        | kept.len! == 1 = format "{split.0}::{kept[0]}"
        | _              = format "{split.0}::{{{(.join ", " kept)}}}"
      Some changed
  | _                                   = Some decl
```

Where a path's home is: `sibling_home` inside the crate, `upstream_home` in another
crate, read from its interface files.

```voltaic
names_in : &str -> Vec String
names_in tail =
  trimmed = tail.trim!
  inner   = ((trimmed.strip_prefix '{').and_then (t -> t.strip_suffix '}')).unwrap_or trimmed
  (((inner.split ',').map (n -> n.trim!.to_string!)).filter (n -> not n.is_empty!)).collect!

data Home
  source  String
  program Program
  names   (Vec String)
  escaped (Vec (String, String))

sibling_home : &Path -> &str -> Option Home
sibling_home root path =
  target = sibling root path
  | (std.fs.read_to_string $ &target.0) is Ok raw =
    source = voltaic_text (&target.0) raw
    | (voltaic_parser.parse_source $ &source) is Ok program =
      kinded    = crate.lowering.kinded_classes $ &program
      templates = templates_of (&program) $ kinded.as_slice!
      escaped   = escapes (&program) kinded.as_slice! $ templates.as_slice!
      Some (Home source: source program: program names: target.1 escaped: escaped)
    | _                                                     = None
  | _                                             = None

upstream_home : &Path -> &str -> Option Home
upstream_home from path =
  named = (crate.resolve.crate_of path)?
  split = path.split_once "::"
  inner = (split.1.rsplit_once "::")?
  file  = crate.packages.crate_vlt_dir from (&named)
  it = inner.0.split "::"
  loop
    Some segment = it.next! else break
    file = file.join segment
  literate = file.with_extension "vlt.md.sig"
  file.set_extension "vlt.sig"
  | not file.is_file! =
    file = literate

  | (std.fs.read_to_string $ &file) is Ok text =
    read = read_published $ &text
    | read.0.trim!.is_empty! = None
    | _                      =
      | (voltaic_parser.parse_source $ &read.0) is Ok program = Some (Home source: read.0 program: program names: (names_in inner.1) escaped: read.1)
      | _                                                     = None
  | _                                          = None

sibling : &Path -> &str -> Option (PathBuf, Vec String)
sibling root path = 'done
  rest  = path.strip_prefix "crate::"
  split = (rest.rsplit_once "::")?
  file  = root.to_path_buf!
  it = split.0.split "::"
  loop
    Some segment = it.next! else break
    file = file.join segment
  literate = file.with_extension "vlt.md"
  file.set_extension "vlt"
  | not file.is_file! =
    file = literate
  | not file.is_file! =
    break 'done None
  Some (file, names_in split.1)

crate_root : &Path -> Option PathBuf
crate_root from = 'done
  canonical = from.canonicalize!.ok!
  here      = canonical.parent!? .to_path_buf!
  start     = here.clone!
  climbed   = 0
  loop
    | not (climbed < 8) =
      break

    | ["lib.vlt", "main.vlt", "lib.vlt.md", "main.vlt.md"].iter!.any (name -> (here.join name).is_file!) =
      break 'done Some here
    Some up = here.parent! else break 'done Some start
    here = up.to_path_buf!
    climbed += 1
  Some start
```

`templates_of` lists a program's template functions, and `escapes` the names a
template mentions that are declared outside it.

```voltaic
end_of : &Program -> usize
end_of program =
  end = 0
  it = program.items.iter!
  loop
    Some item = it.next! else break
    end = end.max (item.span!.1)
  it = program.trailing.iter!
  loop
    Some t = it.next! else break
    end = end.max t.span.1
  end + 1

templates_of : &Program -> &[String] -> Vec String
templates_of program kinded =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and published item kinded = found.push f.name.text.clone!
  found

escapes : &Program -> &[String] -> &[String] -> Vec (String, String)
escapes program kinded templates =
  local : Vec String = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | not published item kinded and top_name item is Some name = local.push name
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f =
      | not templates.contains (&f.name.text) = ()
      | _                                     =
        text = format "{f | ?}"
        it1 = local.iter!
        loop
          Some name = it1.next! else break
          | text.contains (&format "text: {name | ?}") = found.push (f.name.text.clone!, name.clone!)
  found

top_name : &Item -> Option String
top_name (Item.Fn f) = Some $ f.name.text.clone!
top_name (Item.Data d) = Some $ d.name.text.clone!
top_name (Item.Const c) = Some $ c.name.text.clone!
top_name (Item.Type a) = Some $ a.name.text.clone!
top_name _ = None

test "an import's last segment names one item or a braced group"
  assert_eq ((names_in "both").join "|") "both"
  assert_eq ((names_in "{{both, Monad}}").join "|") "both|Monad"

home_path : &str -> &str
home_path path = ((path.rsplit_once "::").map (pair -> pair.0)).unwrap_or path
```
