# `@derive … via`

`@derive PartialOrd Ord via Reverse` above a one-field `data` derives the classes by
delegating to a wrapper around the field. The emitter generates the instances; this
check refuses the uses that could not compile, each with help that says what is
required.

`check` first lists every data type with whether it can act as a wrapper, then walks
the items for the attribute. A wrapper the file imports, from another file of the crate or
from another crate, is taken as one: its declaration is not in view, and whether
`W(&self.0)` can be built is a check rustc makes on the emitted impl (#530).

```voltaic
import voltaic_ast.{ConstructorFields, DataDecl, Item, Program, Span}
import voltaic_diag.Code
import voltaic_lexer.Trivia

import crate.annotate.Unresolved

ELIGIBLE : &[&str] = &["PartialEq", "Eq", "PartialOrd", "Ord", "Hash", "Debug", "Display"]
RETURNS_SELF : &[(&str, &str)] = &[("Clone", "clone"), ("Copy", "clone"), ("Default", "default"), ("Add", "add"), ("Sub", "sub"), ("Mul", "mul"), ("Div", "div"), ("Rem", "rem"), ("Neg", "neg"), ("Not", "not"), ("From", "from")]
KNOWN_WRAPPERS : &[&str] = &["Reverse"]
SPELLING_HELP : &str = "write the classes, then `via`, then one wrapper type, as in `@derive PartialOrd Ord via Reverse` above a one-field `data`: each class is implemented by delegating to the wrapper built around a reference to the field (#151)."
FIELD_HELP : &str = "a via-derive builds the wrapper around a reference to the declaration's one field, as in `Reverse(&self.0)`, so only a `data` with exactly one field and no type parameters qualifies (#151)."
SELF_HELP : &str = "a delegating impl calls the wrapper's method and hands back what it returns, so a class qualifies only when its methods take `&self` or `&Self` and none returns `Self`: `PartialEq`, `Eq`, `PartialOrd`, `Ord`, `Hash`, `Debug` and `Display` (#151)."
WRAPPER_HELP : &str = "the wrapper is built as `W(&self.0)`, so it must be a one-field `data` whose field's type is its own type parameter, as `data Folded a` holding an `a` is, or `std::cmp::Reverse` (#151)."

pub(crate) check : &Program -> Vec Unresolved
check program =
  wrappers : Vec (String, bool) = Vec.new!
  gather wrappers $ program.items.as_slice!
  imports = (crate.dependency.imported_paths program).into_iter!
  loop
    Some pair = imports.next! else break
    | not wrappers.iter!.any (w -> w.0 == pair.1) = wrappers.push (pair.1, true)
  mut found : Vec Unresolved = Vec.new!
  walk found wrappers.as_slice! $ program.items.as_slice!
  found
```

`single_field` gives the type of a declaration's one field. `referable` says whether a
declaration can wrap a reference: a single field whose type is the declaration's own
type parameter.

```voltaic
gather : &mut Vec (String, bool) -> &[Item] -> ()
gather found items =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d   = found.push (d.name.text.clone!, referable d)
    | item is Item.Module m = gather found $ m.items.as_deref!.unwrap_or_default!
    | _                     = ()

single_field : &DataDecl -> Option String
single_field d =
  | d.constructors.len! != 1 or d.is_union = None
  | _                                      =
    only = &d.constructors[0]
    | only.name.text != d.name.text                                        = None
    | &only.fields is ConstructorFields.Tuple types and types.len! == 1    = Some $ types[0].text.clone!
    | &only.fields is ConstructorFields.Record fields and fields.len! == 1 = Some $ fields[0].ty.text.clone!
    | _                                                                    = None

referable : &DataDecl -> bool
referable d =
  | single_field d is Some field = d.generics.len! == 1 and d.generics[0] == field
  | _                            = false

width : &ConstructorFields -> usize
width (ConstructorFields.Tuple types) = types.len!
width (ConstructorFields.Record fields) = fields.len!
width _ = 0

shape_of : &DataDecl -> String
shape_of d =
  name          = &d.name.text
  count : usize = (d.constructors.iter!.map (c -> width $ &c.fields)).sum!
  | d.constructors.len! > 1  = format "`{name}` has {(d.constructors.len!)} constructors"
  | not d.generics.is_empty! = format "`{name}` has type parameters"
  | _                        = format "`{name}` has {count} fields"
```

`check_one` checks one attribute. The classes and one wrapper must be named. The
declaration must be a `data` with exactly one field and no type parameters. Each class
must be one whose methods only take `self` by reference and do not return `Self`,
since the delegating instance hands back what the wrapper returns. The wrapper must be
referable, or one of the known standard wrappers.

```voltaic
refusal : Span -> String -> &str -> Unresolved
refusal span shown help = Unresolved name: help.to_string! shown: shown span: span code: Code.ViaShape related: Vec.new!

walk : &mut Vec Unresolved -> &[(String, bool)] -> &[Item] -> ()
walk found wrappers items =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Module m = walk found wrappers $ m.items.as_deref!.unwrap_or_default!
    marks = (voltaic_ast.leading item).iter!
    loop
      Some t = marks.next! else break
      | voltaic_ast.via_derive t is Some parts = check_one found wrappers item t parts

check_one : &mut Vec Unresolved -> &[(String, bool)] -> &Item -> &Trivia -> (Vec String, Vec String) -> ()
check_one found wrappers item t parts = 'done
  span = t.span
  | parts.0.is_empty! or parts.1.len! != 1 =
    found.push $ refusal span "`@derive … via` names its classes, then `via`, then one wrapper type".to_string! SPELLING_HELP
    ()
  | _                                      =
    d =
      | item is Item.Data d = d
      | _                   =
        found.push $ refusal span "`@derive … via` goes above a one-field `data`".to_string! FIELD_HELP
        break 'done ()
    name = &d.name.text
    | not d.generics.is_empty! or (single_field d).is_none! = found.push $ refusal span (format "`@derive … via` needs a `data` with exactly one field, and {(shape_of d)}") FIELD_HELP
    classes = parts.0.iter!
    loop
      Some named = classes.next! else break
      | ELIGIBLE.contains (&named.as_str!)                         = ()
      | RETURNS_SELF.iter!.find (p -> p.0 == named) is Some method = found.push $ refusal span (format "`{named}` cannot be derived through a wrapper: `{named}::{method.1}` returns `Self`, and the wrapper's would return the wrapper, not `{name}`") SELF_HELP
      | _                                                          = found.push $ refusal span (format "`{named}` cannot be derived through a wrapper: its methods are not known to take only `&self` and `&Self` and return no `Self`") SELF_HELP
    wrapper = &parts.1[0]
    short   = (wrapper.rsplit "::").next!.unwrap_or wrapper
    | wrappers.iter!.find (w -> w.0 == short) is Some known =
      | not known.1 = found.push $ refusal span (format "`{short}` has no reference form: it is not a one-field `data` over its own type parameter, so `{short}(&self.0)` cannot be built") WRAPPER_HELP
    | KNOWN_WRAPPERS.contains (&short)                      = ()
    | _                                                     = found.push $ refusal span (format "`{short}` has no known reference form: it is not declared in this file, so whether `{short}(&self.0)` can be built cannot be seen") WRAPPER_HELP
    ()
```
