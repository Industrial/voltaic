# Exports to Python

`@voltaic::export <crate>` above a function or a `data` makes it callable from Python
through the named binding crate, and `@!voltaic::export <crate> module = <name>` in the
crate's root file names the Python module. This pass checks every export against what
the binding can carry, attaches the binding's macros, and appends the module
declaration that gathers the exports. [doc 119, Python Bindings](<../../../docs/119 - 121 - Python Bindings.md>) is the design.

`Seen` is one export attribute, as its words and span. `Export` is one accepted export:
its name, its binding crate and its span.

```voltaic
import std.path.{Path, PathBuf}

import voltaic_ast.{ConstructorFields, DataDecl, FnDecl, Ident, ImportDecl, InlineRust, Item, ModuleDecl, Program, Span, Trivia, TriviaKind, Visibility}
import voltaic_diag.Code
import voltaic_lattice.{Inferred, Outcome, Ty}

import crate.annotate.Unresolved

ATTRIBUTE : &str = "voltaic::export"
GLUE : &str = "__vlt_python"
FUNCTION_MACRO : &str = "pyfunction"
CLASS_MACRO : &str = "pyclass(get_all, set_all)"
METHODS_MACRO : &str = "pymethods"
OPEN : char = '{'
CLOSE : char = '}'
MODULE_MACRO : &str = "pymodule"
MEMBER_MACRO : &str = "pymodule_export"
NAME_HELPER : &str = "pyo3"
PRIMITIVES : &[&str] = &["i8", "i16", "i32", "i64", "u8", "u16", "u32", "u64", "isize", "usize", "f32", "f64", "bool", "char"]
TYPE_HELP : &str = "a function exported to Python takes and returns integers up to 64 bits, `f32`, `f64`, `bool`, `char`, `()`, `String` and `&str`, `Vec`, `Option` and tuples of those, and a `pub data` exported as a class in the same file. Any other reference, a slice, a generic that is still polymorphic, a function and a data type that is not exported are refused. A function's whole return value may be a `Result` of those (doc 119 §3)."
SHAPE_HELP : &str = "an export is written `@voltaic::export <crate>` above one function or `data`, naming the crate that provides `pyfunction`, `pyclass` and `pymodule`, and `@!voltaic::export <crate> module = <name>` once in the crate's root file, which names the Python module (doc 119 §2)."
SITE_HELP : &str = "an exported function or class is `pub`, a free function or a `data`, and the one `pymodule` is written in the crate's root file, which gathers the exports of its sibling files from their `.vlt.sig` (doc 119 §4)."
CLASS_HELP : &str = "a class exported to Python is a `pub data` with one constructor of named fields, no type parameters and every field a type Python can hold; it gets `#[pyclass(get_all, set_all)]` and a `#[new]` that takes the fields in order, and it needs `Clone` to be taken by value (doc 119 §3)."
ERROR_HELP : &str = "a `Result` returned to Python raises its error as an exception, so the error is a named type for which the author has written `From<E> for PyErr` (or is `PyErr` itself); the compiler names no crate and rustc checks the conversion (doc 119 §3)."

data Seen
  words (Vec String)
  span  Span

data Export
  name    String
  binding String
  span    Span
```

`export` visits every item. A marked function goes to `check_function` and a marked
`data` to `check_class`; a mark on anything else, or inside a nested module, is
refused. In the root file it then requires exactly one module declaration, a module
name Python can import, and the same binding crate on every export, and appends the
glue item. In any other file the exports are only checked, because the root file
gathers them.

```voltaic
pub(crate) export : &mut Program -> &Path -> &[Inferred] -> &Outcome -> Vec Unresolved
export program from definitions outcome =
  open = Vec.new!
  declared : Vec Seen = Vec.new!
  mut exported : Vec Export = Vec.new!
  mut methods : Vec (String, Item) = Vec.new!
  classes = classes_of program
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    take_seen (crate.lowering.leading_mut item) declared true ""
    | item is Item.Fn f                          =
      mut seen : Vec Seen = Vec.new!
      take_seen (&mut f.leading) (&mut seen) false FUNCTION_MACRO
      | not seen.is_empty! = check_function f seen.as_slice! definitions outcome classes.as_slice! open $ exported
    | item is Item.Data d                        =
      mut seen : Vec Seen = Vec.new!
      take_seen (&mut d.leading) (&mut seen) false CLASS_MACRO
      | not seen.is_empty! = check_class d seen.as_slice! classes.as_slice! open exported $ methods
    | item is Item.Module m and m.items.is_some! = refuse_nested (m.items.as_mut!.unwrap!) $ open
    | _                                          =
      mut stray : Vec Seen = Vec.new!
      take_seen (crate.lowering.leading_mut item) (&mut stray) false ""
      refuse_site stray.as_slice! "`@voltaic::export` goes above a function or a `data`: it is what a Python module can call" $ open
  each = methods.into_iter!
  loop
    Some pair = each.next! else break
    mut at = None
    scan = program.items.iter!.enumerate!
    loop
      Some entry = scan.next! else break
      | entry.1 is Item.Data d and d.name.text == pair.0 =
        at = Some entry.0
    | at is Some index = program.items.insert (index + 1) pair.1
  mut trailing : Vec Seen = Vec.new!
  take_seen (&mut program.trailing) trailing true ""
  declared.extend trailing
  | not is_root from =
    | not exported.is_empty! and not declared.is_empty! = open.push $ site "the module is written in the crate's root file, which gathers this file's exports from its `.vlt.sig`".to_string! declared[0].span
    open
  | _                =
    elsewhere = gathered from
    | exported.is_empty! and elsewhere.is_empty! = open
    | _                                          =
      first = (exported.first!.map (one -> one.span)).unwrap_or program.span
      | declared.first! is Some declaration =
        | declared.len! > 1           =
          open.push $ shape "a crate has one Python module, and its name is given once" declared[1].span
          open
        | declaration.words.is_empty! =
          open.push $ shape "`@!voltaic::export` names the crate that provides the macros, and none is named" declaration.span
          open
        | _                           =
          | (module_of $ declaration.words.as_slice!) is Some pyname =
            | not is_name (&pyname)                                                                                                         =
              open.push $ shape (&format "`{pyname}` is not a name Python can import") declaration.span
              open
            | exported.iter!.any (one -> one.binding != declaration.words[0]) or elsewhere.iter!.any (one -> one.0 != declaration.words[0]) =
              open.push $ shape "every export in a crate names the same binding crate as the module does" first
              open
            | not open.is_empty!                                                                                                            = open
            | _                                                                                                                             =
              at = end_of program
              names : Vec String = (exported.iter!.map (one -> one.name.clone!)).collect!
              names.extend (elsewhere.iter!.map (one -> one.1.clone!))
              program.items.push $ glue (&declaration.words[0]) (&pyname) names.as_slice! at
              open
          | _                                                        =
            open.push $ shape "this crate exports to Python and never says what the module is called: `@!voltaic::export <crate> module = <name>`" declaration.span
            open
      | _                                   =
        open.push $ shape "this crate exports to Python and never says what the module is called" first
        open
```

`exported_names` lists what a program exports. `gathered` reads the exports of the
crate's other files, so the root file's module can name them.

```voltaic
pub exported_names : &Program -> Vec String
exported_names program =
  mut found : Vec String = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and f.owner.is_none! and f.visibility == Visibility.Public = named_exports (&f.leading) (&f.name.text) $ found
    | item is Item.Data d and d.visibility == Visibility.Public                    = named_exports (&d.leading) (&d.name.text) $ found
    | _                                                                            = ()
  found

named_exports : &[Trivia] -> &str -> &mut Vec String -> ()
named_exports leading name found =
  it = leading.iter!
  loop
    Some t = it.next! else break
    | t.kind == TriviaKind.Attribute and words_of (&t.text) is Some words and not words.is_empty! = found.push $ format "{words[0]} {name}"

gathered : &Path -> Vec (String, String)
gathered from =
  found : Vec (String, String) = Vec.new!
  | crate.resolve.vlt_above from is Some dir =
    paths : Vec PathBuf = Vec.new!
    crate.resolve.gather (&dir) $ &mut paths
    paths.sort!
    own = crate.resolve.own_sidecar from
    it = paths.iter!
    loop
      Some path = it.next! else break
      canonical = path.canonicalize!.unwrap_or $ path.clone!
      | canonical == own                      = ()
      | std.fs.read_to_string path is Ok text =
        published = voltaic_lattice.read_sidecar $ &text
        relative  = (path.strip_prefix (&dir)).unwrap_or path
        stem      = crate.literate.sidecar_stem $ relative.to_string_lossy!.as_ref!
        | stem == "lib" or stem == "main" = ()
        | _                               =
          modname = stem.replace "/" "::"
          each = published.exports.iter!
          loop
            Some row = each.next! else break
            | row.split_once ' ' is Some halves = found.push (halves.0.to_string!, format "{modname}::{halves.1}")
    found
  | _                                        = found
```

`check_class` accepts a public `data` with one constructor of named fields, no type
parameters and exportable field types, and adds the class macro and a constructor
method. `check_function` accepts a public free function whose inferred parameter and
return types are exportable. A `Result` is allowed as the return type when its error
is a named type.

```voltaic
classes_of : &Program -> Vec String
classes_of program =
  found : Vec String = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d and d.leading.iter!.any (t -> t.kind == TriviaKind.Attribute and (words_of $ &t.text).is_some!) = found.push $ d.name.text.clone!
  found

check_class : &mut DataDecl -> &[Seen] -> &[String] -> &mut Vec Unresolved -> &mut Vec Export -> &mut Vec (String, Item) -> ()
check_class d seen classes open exported methods =
  | seen.len! > 1           =
    open.push $ shape "a data type is exported once" seen[1].span
    ()
  | seen[0].words.is_empty! =
    open.push $ shape "`@voltaic::export` names the crate that provides the macros, as in `@voltaic::export <crate>`, and none is named" seen[0].span
    ()
  | _                       =
    why =
      | d.visibility != Visibility.Public                               = Some "it is exported to Python, so it must be `pub`"
      | not d.generics.is_empty!                                        = Some "a Python class has no type to give a generic"
      | d.is_union or d.refinement.is_some! or d.constructors.len! != 1 = Some "a class is one constructor with named fields, not a union, an enum or a refined type"
      | not has_named_fields (&d.constructors[0].fields)                = Some "a class has named fields"
      | _                                                               = None
    | why is Some shown =
      open.push $ class_refusal (format "`{d.name.text}` cannot be exported as a Python class: {shown}") d.span
      ()
    | _                 =
      | &d.constructors[0].fields is ConstructorFields.Record fields =
        before = open.len!
        each = fields.iter!
        loop
          Some field = each.next! else break
          typed = voltaic_lattice.read $ &field.ty
          | exportable (&typed) (&[]) classes is Some reason = open.push $ refusal (format "field `{field.name.text}` of the class `{d.name.text}` has type `{typed}`, which Python cannot hold: {reason}") field.span
        | open.len! != before = ()
        | _                   =
          params : Vec String = (fields.iter!.map (field -> format "{field.name.text}: {field.ty.text}")).collect!
          names : Vec String = (fields.iter!.map (field -> field.name.text.clone!)).collect!
          binding = seen[0].words[0].clone!
          code = format "#[{binding}::{METHODS_MACRO}]\nimpl {d.name.text} {OPEN}\n    #[new]\n    fn __vlt_new({(.join ", " (.as_slice params))}) -> Self {OPEN}\n        {d.name.text} {OPEN} {(.join ", " (.as_slice names))} {CLOSE}\n    {CLOSE}\n{CLOSE}"
          methods.push (d.name.text.clone!, Item.InlineRust (InlineRust code: code span: d.span leading: Vec.new!))
          exported.push (Export name: d.name.text.clone! binding: binding span: d.span)
          ()
        ()
      | _                                                            = ()
      ()
    ()

check_function : &mut FnDecl -> &[Seen] -> &[Inferred] -> &Outcome -> &[String] -> &mut Vec Unresolved -> &mut Vec Export -> ()
check_function f seen definitions outcome classes open exported =
  | seen.len! > 1                     =
    open.push $ shape "a function is exported once" seen[1].span
    ()
  | seen[0].words.is_empty!           =
    open.push $ shape "`@voltaic::export` names the crate that provides the macros, as in `@voltaic::export <crate>`, and none is named" seen[0].span
    ()
  | f.owner.is_some!                  =
    open.push $ site (format "`{f.name.text}` is a member of a type, and only a free function can be exported") f.span
    ()
  | f.visibility != Visibility.Public =
    open.push $ site (format "`{f.name.text}` is exported to Python, so it must be `pub`: the module is a child, and the macro's error would point at generated code") f.span
    ()
  | _                                 =
    before = open.len!
    | definitions.iter!.find (d -> d.name == f.name.text and d.owner.is_none!) is Some d =
      judged = d.judged outcome
      taken  = peel (&judged) $ f.sig.params.len!
      each = f.sig.params.iter!.zip taken.0.iter!
      loop
        Some pair = each.next! else break
        | exportable pair.1 f.sig.generics.as_slice! classes is Some reason =
          at =
            | pair.0.span.0 == pair.0.span.1 = f.span
            | _                              = pair.0.span
          open.push $ refusal (format "parameter `{pair.0.name.text}` of `{f.name.text}` has type `{pair.1}`, which Python cannot take: {reason}") at
      | result_of (&taken.1) is Some pair                                     =
        | exportable (&pair.0) f.sig.generics.as_slice! classes is Some reason = open.push $ refusal (format "the success value of `{f.name.text}` has type `{pair.0}`, which Python cannot receive: {reason}") f.span
        | named_error (&pair.1) f.sig.generics.as_slice! is Some reason        = open.push $ error_refusal (format "the error of `{f.name.text}` has type `{pair.1}`, which cannot be named as a raised exception: {reason}") f.span
      | exportable (&taken.1) f.sig.generics.as_slice! classes is Some reason = open.push $ refusal (format "the return value of `{f.name.text}` has type `{taken.1}`, which Python cannot receive: {reason}") f.span
    | open.len! == before and not f.sig.generics.is_empty!                               = open.push $ refusal (format "`{f.name.text}` is generic over `{f.sig.generics[0]}`, and a Python function has no type to give it") f.span
    exported.push (Export name: f.name.text.clone! binding: seen[0].words[0].clone! span: f.span)
    ()
```

The type tests. `exportable` returns the reason a type cannot cross, or `None`.
The primitives, `String`, `&str`, the exported classes, and `Vec`, `Option` and tuples
of those can.

```voltaic
peel : &Ty -> usize -> (Vec Ty, Ty)
peel ty count =
  params = Vec.new!
  rest   = ty
  left   = count
  loop
    | left == 0                                                                              =
      break
    | rest is Ty.Con { name, args, .. } and name == voltaic_lattice.ARROW and args.len! == 2 =
      params.push $ args[0].clone!
      rest = &args[1]
      left -= 1
    | _                                                                                      =
      break
  (params, rest.clone!)

exportable : &Ty -> &[String] -> &[String] -> Option String
exportable ty generics classes =
  | ty is Ty.Nil                       = None
  | ty is Ty.Hole _ or Ty.Apply { .. } = Some $ "it is still polymorphic after solving".to_string!
  | ty is Ty.Con { name, args, .. }    = exportable_con name args.as_slice! generics classes

result_of : &Ty -> Option (Ty, Ty)
result_of (Ty.Con { name, args, .. }) =
  base = (name.rsplit "::").next!.unwrap_or name
  | base == "Result" and args.len! == 2 = Some (args[0].clone!, args[1].clone!)
  | _                                   = None
result_of _ = None

named_error : &Ty -> &[String] -> Option String
named_error ty generics = 'done
  Ty::Con {
    name,
    ..
  } = ty else break 'done Some $ "it is not a named type".to_string!
  | generics.iter!.any (g -> g == name)                                                             = Some $ "it is a generic, and a Python function has no type to give it".to_string!
  | name == voltaic_lattice.ARROW or name == voltaic_lattice.TUPLE or name == "&" or name == "&mut" = Some $ "it is a function, a tuple or a reference, and not a named type".to_string!
  | _                                                                                               = None

is_str : &Ty -> bool
is_str (Ty.Con { name, args, .. }) = name == "str" and args.is_empty!
is_str _ = false

exportable_con : &str -> &[Ty] -> &[String] -> &[String] -> Option String
exportable_con name args generics classes = 'done
  base = (name.rsplit "::").next!.unwrap_or name
  | classes.iter!.any (c -> c == base) and args.is_empty!  = None
  | generics.iter!.any (g -> g == name)                    = Some $ "it is a generic, and a Python function has no type to give it".to_string!
  | name == voltaic_lattice.ARROW                          = Some $ "it is a function".to_string!
  | name == "&" and args.len! == 1 and is_str (&args[0])   = None
  | name == "&" or name == "&mut"                          = Some $ "it is a reference other than `&str`".to_string!
  | name == voltaic_lattice.TUPLE                          =
    each = args.iter!
    loop
      Some one = each.next! else break
      | exportable one generics classes is Some reason =
        break 'done Some reason
    None
  | base == "Result"                                       = Some $ "it is a `Result` nested inside another type: only a function's whole return value can be one, and its error is raised".to_string!
  | base == "String" and args.is_empty!                    = None
  | (base == "Vec" or base == "Option") and args.len! == 1 = exportable (&args[0]) generics classes
  | PRIMITIVES.contains (&base) and args.is_empty!         = None
  | _                                                      = Some $ format "`{base}` is not a type Python has a conversion for"
```

`take_seen` removes the export attributes from an item's trivia, records them, and
puts the binding's macro in their place. `module_of` reads the module name from a
declaration's words.

```voltaic
take_seen : &mut Vec Trivia -> &mut Vec Seen -> bool -> &str -> ()
take_seen leading found inner replacement =
  held = std.mem.take leading
  kept : Vec Trivia = Vec.new!
  it = held.into_iter!
  loop
    Some t = it.next! else break
    wanted =
      | inner = t.kind == TriviaKind.InnerAttribute
      | _     = t.kind == TriviaKind.Attribute
    | wanted and words_of (&t.text) is Some words =
      found.push (Seen words: words.clone! span: t.span)
      | not replacement.is_empty! and not words.is_empty! = kept.push (Trivia kind: TriviaKind.Attribute text: (format "{words[0]}::{replacement}") span: t.span)
    | _                                           = kept.push t
  leading.extend kept

words_of : &str -> Option (Vec String)
words_of text =
  rest = text.trim!.strip_prefix ATTRIBUTE
  | rest.chars!.next!.is_some_and (c -> c.is_alphanumeric! or c == '_') = None
  | _                                                                   =
    trimmed = rest.trim!
    inner = ((trimmed.strip_prefix '(').and_then (r -> r.strip_suffix ')')).unwrap_or trimmed
    found : Vec String = (((inner.split ',').map (w -> w.trim!.to_string!)).filter (w -> not w.is_empty!)).collect!
    Some found

module_of : &[String] -> Option String
module_of words = 'done
  it = words.iter!
  loop
    Some word = it.next! else break
    | word.strip_prefix "module" is Some rest and rest.trim_start!.starts_with '=' =
      named = (rest.trim_start!.trim_start_matches '=').trim!
      | not named.is_empty! =
        break 'done Some $ named.to_string!
  None

is_name : &str -> bool
is_name text =
  mut chars = text.chars!
  | chars.next! is Some first = (first.is_alphabetic! or first == '_') and chars.all (c -> c.is_alphanumeric! or c == '_')
  | _                         = false

ROOT_FILES : &[&str] = &["lib.vlt", "lib.vlt.md", "main.vlt", "main.vlt.md"]

is_root : &Path -> bool
is_root from =
  | from.file_name!.and_then (n -> n.to_str!) is Some file =
    | ROOT_FILES.contains (&file) = true
    | _                           =
      | from.parent! is Some dir = not ROOT_FILES.iter!.any (name -> (dir.join name).is_file!)
      | _                        = true
  | _                                                      = true
```

`glue` builds the appended item: inline Rust declaring the Python module and
re-exporting every exported name into it.

```voltaic
refuse_nested : &mut [Item] -> &mut Vec Unresolved -> ()
refuse_nested items open =
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    mut seen : Vec Seen = Vec.new!
    take_seen (crate.lowering.leading_mut item) (&mut seen) false ""
    refuse_site seen.as_slice! "an export inside a module is not in the crate's root, which is where the one Python module is written" open
    | item is Item.Module m and m.items.is_some! = refuse_nested (m.items.as_mut!.unwrap!) open

refuse_site : &[Seen] -> &str -> &mut Vec Unresolved -> ()
refuse_site seen shown open =
  it = seen.iter!
  loop
    Some one = it.next! else break
    open.push $ site shown.to_string! one.span

end_of : &Program -> Span
end_of program =
  end = 0
  it = program.items.iter!
  loop
    Some item = it.next! else break
    end = end.max (item.span!.1)
  (end, end)

glue : &str -> &str -> &[String] -> Span -> Item
glue crate_path pyname names at =
  members : Vec Item = Vec.new!
  it = names.iter!
  loop
    Some name = it.next! else break
    members.push $ Item.Import (ImportDecl
      path: format "super::{name}"
      alias: None
      visibility: Visibility.Private
      span: at
      leading: vec $ attribute MEMBER_MACRO at)
  Item.Module (ModuleDecl
    name: Ident text: GLUE.to_string! span: at
    items: Some members
    visibility: Visibility.Private
    span: at
    leading: vec (attribute (&format "{crate_path}::{MODULE_MACRO}") at) (attribute (&format "{NAME_HELPER}(name = \"{pyname}\")") at))

attribute : &str -> Span -> Trivia
attribute text at = Trivia kind: TriviaKind.Attribute text: text.to_string! span: at
```

The refusals, one constructor per help text.

```voltaic
refusal : String -> Span -> Unresolved
refusal shown span = Unresolved
  name: TYPE_HELP.to_string!
  shown: shown
  span: span
  code: Code.ExportType
  related: Vec.new!

shape : &str -> Span -> Unresolved
shape shown span = Unresolved
  name: SHAPE_HELP.to_string!
  shown: shown.to_string!
  span: span
  code: Code.ExportShape
  related: Vec.new!

site : String -> Span -> Unresolved
site shown span = Unresolved
  name: SITE_HELP.to_string!
  shown: shown
  span: span
  code: Code.ExportSite
  related: Vec.new!

class_refusal : String -> Span -> Unresolved
class_refusal shown span = Unresolved
  name: CLASS_HELP.to_string!
  shown: shown
  span: span
  code: Code.ExportClass
  related: Vec.new!

error_refusal : String -> Span -> Unresolved
error_refusal shown span = Unresolved
  name: ERROR_HELP.to_string!
  shown: shown
  span: span
  code: Code.ExportError
  related: Vec.new!

has_named_fields : &ConstructorFields -> bool
has_named_fields (ConstructorFields.Record _) = true
has_named_fields _ = false
```
