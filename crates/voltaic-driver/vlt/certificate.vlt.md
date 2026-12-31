# Effect certificates for a dependency

`voltaic sig --deny` reads the rows Lattice infers, and a row used to stop at the crates.io
boundary. A certificate carries it across: the command line lifts each dependency's Rust
to Voltaic with `voltaic_lift`, and this page infers the rows of what was lifted, marks
what could not be read as unknown, and writes the result as text the command line caches.
The lifting itself stays in the command line, because `voltaic_lift` links `syn` and this
crate must not. [Doc 93 §10.20](<../../../docs/93 - 95 - Effect Rows.md#1020-the-gate-crosses-the-cratesio-boundary-industrialvoltaic533>)
is the design, and [doc 144 §6](<../../../docs/144 - Voltaic 4 Measurements.md#6-voltaic-lift-on-five-dependencies-533-leaf-1>)
the measurement that preceded it.

A `Certified` is one item of a lifted file: the file it came from, its line in the lifted
text, its name, the labels of its row, and why its row is unknown when it is. A
`Certificate` is every item of one package, at one version, with one set of features.

```voltaic
import std.cell.RefCell
import std.path.Path

import voltaic_ast.{ClassMember, Expr, FnDecl, Item}

import crate.visit.Pass

@derive Debug Clone PartialEq Eq
pub data Certified
  pub file    String
  pub line    usize
  pub name    String
  pub row     (Vec String)
  pub unknown (Option String)

@derive Debug Clone PartialEq Eq
pub data Certificate
  pub package  String
  pub version  String
  pub features (Vec String)
  pub items    (Vec Certified)

pub CERTIFICATE_FORMAT : &str = "voltaic-certificate 1"
```

`certify` reads one lifted file. Every definition Lattice infers is an item with its row,
and three things make a definition's row unknown: a `rust` block in its body, a macro
outside the [standard macro table](../../voltaic-ast/vlt/std_macro.vlt.md), and a call
through a trait object or a function passed to it, which shows as `dyn` in its signature or
an effect variable in its row. A top-level `rust` block that runs code is an item of its
own, named by its first line of Rust, and so is an `extern` block. A file that does not
parse is one unknown item.

```voltaic
pub certify : &str -> &Path -> &str -> Vec Certified
certify file at lifted = 'done
  Ok program = voltaic_parser.parse_source lifted else break 'done vec $ whole_file file "its lifted text does not parse"
  crate.annotate.settle_members (&mut program)
  found = crate.annotate.sidecar_report (&program) at
  decls = declared program.items.as_slice!
  items : Vec Certified = Vec.new!
  each = found.definitions.iter!
  loop
    Some definition = each.next! else break
    inferred : Vec String = (definition.row.effects!.iter!.map (e -> e.label!.to_string!)).collect!
    held = decls.iter!.find (d -> d.0 == definition.owner and d.1 == definition.name)
    read =
      | held is Some decl = opaque_of $ &decl.2
      | _                 = (Vec.new!, None)
    added : Vec String  = (read.0.iter!.filter (l -> not inferred.contains l)).cloned!.collect!
    labels : Vec String = (inferred.into_iter!.chain added).collect!
    unknown =
      | read.1.is_some!                         = read.1
      | not definition.row.variables!.is_empty! = Some $ "its row depends on a function passed to it, whose row is not known here".to_string!
      | _                                       = None
    shown =
      | &definition.owner is Some owner = format "{owner}.{definition.name}"
      | _                               = definition.name.clone!
    items.push (Certified
      file: file.to_string!
      line: (voltaic_diag.line_col lifted definition.span.0).0
      name: shown
      row: labels
      unknown: unknown)
  rest = program.items.iter!
  loop
    Some item = rest.next! else break
    | item is Item.InlineRust r and runs_code (&r.code) = items.push (Certified
      file: file.to_string!
      line: (voltaic_diag.line_col lifted r.span.0).0
      name: rust_label $ &r.code
      row: Vec.new!
      unknown: Some $ "it is kept in a `rust` block, which Voltaic does not read".to_string!)
    | item is Item.Extern e                             = items.push (Certified
      file: file.to_string!
      line: (voltaic_diag.line_col lifted e.span.0).0
      name: format "extern {e.abi}"
      row: Vec.new!
      unknown: Some $ "a foreign function's effects are not known".to_string!)
    | _                                                 = ()
  items

pub whole_file : &str -> &str -> Certified
whole_file file why = Certified
  file: file.to_string!
  line: 1
  name: format "file {file}"
  row: Vec.new!
  unknown: Some why.to_string!
```

`declared` lists the functions of a program with their owners, the members of an instance
included, so a definition Lattice inferred can be matched with its syntax. `opaque_of` walks
one function for what Lattice's row cannot see, with `opaque_site` as the hook the
[traversal](visit.vlt.md) calls: the `panic` and `io` a standard macro adds, which the row
walker does not count, and the reason the row is unknown.

```voltaic
declared : &[Item] -> Vec (Option String, String, FnDecl)
declared items =
  found = Vec.new!
  each = items.iter!
  loop
    Some item = each.next! else break
    | item is Item.Fn f           = found.push (f.owner.as_ref!.map (o -> o.text.clone!), f.name.text.clone!, f.clone!)
    | item is Item.Instance block =
      owner = block.target.head.text.clone!
      members = block.members.iter!
      loop
        Some member = members.next! else break
        | member is ClassMember.Method f = found.push (Some owner.clone!, f.name.text.clone!, f.clone!)
    | _                           = ()
  found

pub(crate) opaque_site : &Expr -> &RefCell (Vec Expr) -> ()
opaque_site e found =
  | e is Expr.RustHatch { .. } or Expr.MacroCall { .. } or Expr.MacroVerbatim { .. } = found.borrow_mut!.push e.clone!

PANICKING_MACROS : &[&str] = &["panic", "todo", "unimplemented", "unreachable", "assert", "assert_eq", "assert_ne", "debug_assert", "debug_assert_eq", "debug_assert_ne"]

opaque_of : &FnDecl -> (Vec String, Option String)
opaque_of f =
  sites = RefCell.new $ Vec.new!
  copy  = f.clone!
  crate.visit.rewrite_fn (&mut copy) (Pass.Opaque $ &sites)
  added : Vec String      = Vec.new!
  unknown : Option String = None
  each = sites.into_inner!.into_iter!
  loop
    Some e = each.next! else break
    | e is Expr.RustHatch { .. }   =
      unknown = Some $ "its body holds a `rust` block, which Voltaic does not read".to_string!
    | macro_name (&e) is Some name =
      | PANICKING_MACROS.contains (&name.as_str!) and not added.contains (&"panic".to_string!) = added.push "panic".to_string!
      | name == "dbg" and not added.contains (&"io".to_string!)                                = added.push "io".to_string!
      | voltaic_ast.std_macro (&name) is None and unknown.is_none!                             =
        unknown = Some $ format "it calls the macro `{name}!`, whose expansion Voltaic does not read"
  | unknown.is_none! and through_trait_object f =
    unknown = Some $ "it calls through a trait object, whose implementation is not known here".to_string!
  (added, unknown)

macro_name : &Expr -> Option String
macro_name e =
  | e is Expr.MacroCall { name, .. } or Expr.MacroVerbatim { name, .. } = Some $ ((name.rsplit ([':', '.'])).next!.unwrap_or name).to_string!
  | _                                                                   = None

through_trait_object : &FnDecl -> bool
through_trait_object f =
  written = (f.sig.params.iter!.filter_map (p -> p.ty.as_ref!.map (t -> t.text.clone!))).collect! : Vec String
  result  = f.sig.ret.as_ref!.map (t -> t.text.clone!)
  written.iter!.any (t -> names_dyn t) or result.is_some_and (t -> names_dyn $ &t)

names_dyn : &str -> bool
names_dyn text = (text.split (c -> not (char.is_alphanumeric c or c == '_'))).any (w -> w == "dyn")
```

A top-level `rust` block is an item when it runs code. `runs_code` says one does not when
it holds only comments and attributes, or declares a type, an import, a module by name, a
constant or a static, and derives nothing outside `STD_DERIVES`; a derive outside that list
is a macro whose expansion Voltaic does not read. `rust_label` names a block by its first
line of Rust, as far as the item's name.

```voltaic
STD_DERIVES : &[&str] = &["Debug", "Clone", "Copy", "PartialEq", "Eq", "PartialOrd", "Ord", "Hash", "Default"]

pub(crate) runs_code : &str -> bool
runs_code code =
  | header code is Some line = not (code_free $ &line) or foreign_derive code
  | _                        = foreign_derive code

code_free : &str -> bool
code_free line =
  starts   = ["struct ", "enum ", "union ", "type ", "use ", "extern crate ", "static "]
  constant = line.starts_with "const " and not line.contains " fn "
  declared = line.starts_with "mod " and line.trim_end!.ends_with ';'
  starts.iter!.any (s -> line.starts_with s) or constant or declared

foreign_derive : &str -> bool
foreign_derive code = code.lines!.any (raw -> derives_foreign raw.trim!)

derives_foreign : &str -> bool
derives_foreign line =
  inside = (line.split_once "derive(").map_or "" (p -> p.1)
  names  = (inside.split ([',', ')', ']'])).map (n -> n.trim!)
  line.starts_with "#[" and line.contains "derive(" and (names.filter (n -> not n.is_empty!)).any (n -> not STD_DERIVES.contains (&n))

header : &str -> Option String
header code = 'done
  rows = code.lines!
  loop
    Some raw = rows.next! else break
    line = raw.trim!
    | not (line.is_empty! or line.starts_with '#' or line.starts_with "//") =
      break 'done Some $ unpublished line
  None

unpublished : &str -> String
unpublished line =
  | line.starts_with "pub(" = ((line.split_once ')').map_or line (p -> p.1.trim_start!)).to_string!
  | line.starts_with "pub " = line[4..line.len!].to_string!
  | _                       = line.to_string!

pub(crate) rust_label : &str -> String
rust_label code =
  | header code is Some line and line.starts_with "impl" =
    cut  = (line.find '{').unwrap_or line.len!
    head = line[0..cut].to_string!
    kept = (head.split " where ").next!.unwrap_or "impl"
    kept.trim!.to_string!
  | header code is Some line                             =
    cut = (line.find (['(', '{', '<', ';', '=', ':'])).unwrap_or line.len!
    line[0..cut].trim!.to_string!
  | _                                                    = "rust".to_string!
```

`certificate_key` names a certificate: the package, its version, its features and every
source file with its text, so a path dependency edited without a version bump is lifted
again, then the compiler's fingerprint, so a new compiler infers again. Each field is
hashed with its length, so two fields cannot run together.

```voltaic
pub certificate_key : &str -> &str -> &[String] -> &[(String, String)] -> String
certificate_key package version features files =
  hasher = blake3.Hasher.new!
  field (&mut hasher) CERTIFICATE_FORMAT
  field (&mut hasher) package
  field (&mut hasher) version
  field (&mut hasher) $ &features.join ","
  each = files.iter!
  loop
    Some pair = each.next! else break
    field (&mut hasher) $ &pair.0
    field (&mut hasher) $ &pair.1
  hasher.update (crate.cache.Fingerprint.current!.as_bytes!)
  hasher.finalize!.to_string!

field : &mut blake3.Hasher -> &str -> ()
field hasher text =
  hasher.update (&(.unwrap_or u64.MAX $ u64.try_from $ text.len!).to_le_bytes!)
  hasher.update text.as_bytes!
```

`certificate_text` writes a certificate under a header line, one tab-separated line per
item, and `read_certificate` reads it back, answering `None` for text in any other format,
so a damaged entry is lifted again.

```voltaic
pub certificate_text : &Certificate -> String
certificate_text c =
  package  = plain $ &c.package
  version  = plain $ &c.version
  joined   = c.features.join ","
  features = plain $ &joined
  out      = format "{CERTIFICATE_FORMAT}\npackage\t{package}\t{version}\nfeatures\t{features}\n"
  each = c.items.iter!
  loop
    Some item = each.next! else break
    file   = plain $ &item.file
    name   = plain $ &item.name
    labels = item.row.join ","
    row    = plain $ &labels
    why    = plain $ item.unknown.as_deref!.unwrap_or ""
    out.push_str (&format "item\t{file}\t{item.line}\t{name}\t{row}\t{why}\n")
  out

plain : &str -> String
plain text = text.replace (['\t', '\n']) " "

listed : &str -> Vec String
listed text = (((text.split ',').filter (f -> not f.is_empty!)).map (f -> f.to_string!)).collect!

number : &str -> Option usize
number text = text.parse!.ok!

pub read_certificate : &str -> Option Certificate
read_certificate text =
  rows : Vec (&str)    = text.lines!.collect!
  package : Vec (&str) = (((rows.get 1).map_or "" (r -> *r)).split '\t').collect!
  featured             = (rows.get 2).map_or "" (r -> *r)
  | rows.len! < 3 or rows[0] != CERTIFICATE_FORMAT or package.len! != 3 or package[0] != "package" or not featured.starts_with "features\t" = None
  | _                                                                                                                                       =
    items : Option (Vec Certified) = (rows[3..rows.len!].iter!.map (r -> certified_line r)).collect!
    features = listed $ (featured.strip_prefix "features\t").unwrap_or ""
    items.map (found -> Certificate
      package: package[1].to_string!
      version: package[2].to_string!
      features: features
      items: found)

certified_line : &str -> Option Certified
certified_line line =
  fields : Vec (&str) = (line.split '\t').collect!
  | fields.len! != 6 or fields[0] != "item" = None
  | _                                       =
    unknown =
      | fields[5].is_empty! = None
      | _                   = Some fields[5].to_string!
    (number fields[2]).map (at -> Certified
      file: fields[1].to_string!
      line: at
      name: fields[3].to_string!
      row: listed fields[4]
      unknown: unknown)
```
