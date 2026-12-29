# Writing rustdoc types as Voltaic

[`sig_import`](sig_import.vlt.md) walks a crate's rustdoc JSON and decides which items
get rows; this module writes the types in those rows the way a `.vlt.sig` spells them. A
type that cannot be written makes its row absent rather than wrong. What is written and
what stays opaque is [doc 112 §3](<../../../docs/112 - 114 - Dependency Signatures.md#3-what-is-imported-and-what-is-opaque>).

```voltaic
@!voltaic::propagate

import std::path::Path

import rustdoc_types::{Crate, Function, GenericArg, GenericArgs, GenericBound, GenericParamDefKind, Generics, Id, ItemEnum, Type, WherePredicate}

import crate::sig_import::{CLOSURES, Converted, LETTERS, Own, PRELUDE, Provided, derefed, impl_rows, provided_in, rows_of, visit}
```

`assoc_of` records what each associated type of an impl stands for, so a member's
signature can name it, starting from what `Self` stands for (`Own::of`).

```voltaic
pub(crate) assoc_of : &Crate -> &rustdoc_types::Impl -> &[String] -> Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Own
assoc_of krate block variables start reached crate_name family =
  mut own = start
  mut it = block.items.iter ()
  loop
    Some member_id = it.next () else break
    Some member = krate.index.get member_id else continue
    ItemEnum::AssocType {
      type_,
      ..
    } = &member.inner else continue
    Some ty = type_ else continue
    Some name = member.name.clone () else continue
    | map_type krate ty variables (&own) reached crate_name family is Some shown = own.assoc.push (name, shown)
  own
```

A closure argument is written as a function type. `bounds_of` and `bounds_on` collect
the bounds on an argument, from an `impl Trait` or a type parameter's bounds and `where`
clauses; `closure_of` picks the single `Fn`, `FnMut` or `FnOnce` bound among them, and
`arrow_text` writes its arguments and result
([doc 112 §11.1](<../../../docs/112 - 114 - Dependency Signatures.md#111-closure-arguments>)).

```voltaic
pub(crate) bounds_of : &Generics -> &Type -> Vec GenericBound
bounds_of _ (Type::ImplTrait bounds) = bounds.clone ()
bounds_of generics (Type::Generic n) = bounds_on generics n
bounds_of _ _ = Vec::new ()

pub(crate) bounds_on : &Generics -> &str -> Vec GenericBound
bounds_on generics name =
  mut found = Vec::new ()
  mut it = generics.params.iter ()
  loop
    Some param = it.next () else break
    | param.name == name && &param.kind is GenericParamDefKind::Type { bounds, .. } = found.extend (bounds.iter ().cloned ())
  mut it = generics.where_predicates.iter ()
  loop
    Some predicate = it.next () else break
    | predicate is WherePredicate::BoundPredicate { type_, bounds, .. } && type_ is Type::Generic n && n == name = found.extend (bounds.iter ().cloned ())
  found

pub(crate) closure_of : &[GenericBound] -> Option (&GenericArgs)
closure_of bounds =
  mut found = None
  mut it = bounds.iter ()
  loop
    Some bound = it.next () else break
    GenericBound::TraitBound {
      trait_,
      ..
    } = bound else continue
    | !CLOSURES.contains (&(trait_.path.rsplit "::").next ().unwrap_or "") =
      continue

    | found.is_some () =
      return None
    found := trait_.args.as_deref ()
  found

pub(crate) arrow_text : &Crate -> &GenericArgs -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
arrow_text krate called variables own reached crate_name family =
  GenericArgs::Parenthesized {
    inputs,
    output,
  } = called else return None
  Some returned = output else return None
  | inputs.is_empty () =
    return None
  mut parts : Vec String = Vec::new ()
  mut it = inputs.iter ()
  loop
    Some one = it.next () else break
    parts.push (map_type krate one variables own reached crate_name family)?
  parts.push (map_type krate returned variables own reached crate_name family)?
  Some $ format! \-> "({(.join " -> " parts)})"
```

`is_from` recognises `From`, and `converted_from` writes the type a `From` impl converts
from. `trait_text` writes an implemented trait's name, and `is_for` and
`trait_reachable` decide whether an impl is on the item and its trait is one a caller
can name.

```voltaic
pub(crate) is_from : &Crate -> &rustdoc_types::Path -> bool
is_from krate named = (krate.paths.get (&named.id)).is_some_and (\s -> s.path.join "::" == "core::convert::From" || s.path.join "::" == "std::convert::From")

pub(crate) converted_from : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> String
converted_from krate named reached crate_name family =
  Some written = &named.args else return "*".to_string ()
  GenericArgs::AngleBracketed {
    args,
    ..
  } = written.as_ref () else return "*".to_string ()
  | args.len () == 1 && &args[0] is GenericArg::Type source && map_type krate source (&[]) (&Own::default ()) reached crate_name family is Some shown = shown
  | _                                                                                                                                                 = "*".to_string ()

pub(crate) trait_text : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
trait_text krate named reached crate_name family =
  | reached.iter ().find (\r -> r.0 == named.id) is Some found =
    return Some $ named_in crate_name $ &found.1
  summary = (krate.paths.get (&named.id))?
  whole   = summary.path.join "::"
  | summary.crate_id == 0 =
    return None

  | family.is_empty () =
    return Some whole
  ~(family.iter ().find (\f -> f.0 == whole)).map (\f -> f.1.clone ())

pub(crate) is_for : Id -> &Type -> bool
is_for owner (Type::ResolvedPath p) = p.id == owner
is_for _ _ = false

pub(crate) trait_reachable : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> bool
trait_reachable krate named reached = !krate.index.contains_key (&named.id) || reached.iter ().any (\r -> r.0 == named.id)
```

`variables_of` lists an item's type parameters and declines one with a const parameter.
`function_text` writes a function's signature, arguments then result, with the outer
impl's variables in scope; it declines an `async` or variadic function.

```voltaic
pub(crate) variables_of : &Generics -> Option (Vec String)
variables_of generics =
  mut found = Vec::new ()
  mut it = generics.params.iter ()
  loop
    Some param = it.next () else break
    | &param.kind is GenericParamDefKind::Const { .. } =
      return None

    | &param.kind is GenericParamDefKind::Type { .. } = found.push (param.name.clone ())
  Some found

pub(crate) function_text : &Crate -> &Function -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
function_text krate f outer self_text reached crate_name family =
  | f.header.is_async || f.sig.is_c_variadic =
    return None
  own           = (variables_of $ &f.generics)?
  mut variables = outer.to_vec ()
  variables.extend own
  | variables.len () > LETTERS.len () =
    return None
  mut parts : Vec String = Vec::new ()
  mut it = f.sig.inputs.iter ()
  loop
    Some input = it.next () else break
    held = bounds_of (&f.generics) $ &input.1
    | closure_of (held.as_slice ()) is Some called && arrow_text krate called (variables.as_slice ()) self_text reached crate_name family is Some shown =
      parts.push shown
      continue
    parts.push (map_type krate (&input.1) (variables.as_slice ()) self_text reached crate_name family)?
  | parts.is_empty () = parts.push ("()".to_string ())
  returned =
    | &f.sig.output is Some ty = (map_type krate ty (variables.as_slice ()) self_text reached crate_name family)?
    | _                        = "()".to_string ()
  parts.push returned
  Some $ parts.join " -> "
```

`map_type` writes one type: a path, a type variable as a letter, a reference, a tuple, a
slice or array, `Self` or one of its associated types, in a member scheme a variable's
`Item` as the projection `PROJECTION` and `IntoIter` as `INTO_ITER` (`projection_head`, [#681](https://github.com/Industrial/voltaic/issues/681) item 4), and declines anything else. `path_text` writes a path with its type arguments, and `type_head` names the type
a path resolves to, under the name a caller of this crate uses.

```voltaic
pub(crate) map_type : &Crate -> &Type -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
map_type krate t variables self_text reached crate_name family =
  | t is Type::Primitive p && p == "never"           = None
  | t is Type::Primitive p                           = Some $ p.clone ()
  | t is Type::Generic n && n == "Self"              = self_text.text.clone ()
  | t is Type::Generic n                             =
    at = (variables.iter ().position (\v -> v == n))?
    Some $ LETTERS[at..at + 1].to_string ()
  | t is Type::Tuple items                           =
    | items.is_empty () =
      return Some $ "()".to_string ()

    | items.len () == 1 =
      return None
    mut shown : Vec String = Vec::new ()
    mut it = items.iter ()
    loop
      Some one = it.next () else break
      shown.push (map_type krate one variables self_text reached crate_name family)?
    Some $ format! \-> "({(.join ", " shown)})"
  | t is Type::Slice inner                           =
    held = (map_type krate inner variables self_text reached crate_name family)?
    Some $ format! \-> "[{held}]"
  | t is Type::Array { type_, len }                  =
    held = (map_type krate type_ variables self_text reached crate_name family)?
    Some $ format! \-> "[{held}; {len}]"
  | t is Type::BorrowedRef { is_mutable, type_, .. } =
    held = (map_type krate type_ variables self_text reached crate_name family)?
    | *is_mutable = Some $ format! \-> "&mut {held}"
    | _           = Some $ format! \-> "&{held}"
  | t is Type::ResolvedPath p                        = path_text krate p variables self_text reached crate_name family
  | t is Type::QualifiedPath { name, self_type, .. } =
    | self_type.as_ref () is Type::Generic n && n == "Self" =
      return ~(self_text.assoc.iter ().find (\a -> a.0 == *name)).map (\a -> a.1.clone ())

    | self_text.schemed && projection_head name is Some head && self_type.as_ref () is Type::Generic n =
      at = (variables.iter ().position (\v -> v == n))?
      return Some $ format! \-> "{head}<{(&LETTERS[at..at + 1])}>"
    None
  | _                                                = None

projection_head : &str -> Option (&'static str)
projection_head name =
  | name == "Item"     = Some voltaic_lattice::PROJECTION
  | name == "IntoIter" = Some voltaic_lattice::INTO_ITER
  | _                  = None

path_text : &Crate -> &rustdoc_types::Path -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
path_text krate p variables self_text reached crate_name family =
  head = (type_head krate p reached crate_name family)?
  Some written = &p.args else return Some head
  GenericArgs::AngleBracketed {
    args,
    constraints,
  } = written.as_ref () else return None
  | !constraints.is_empty () =
    return None
  mut shown : Vec String = Vec::new ()
  mut it = args.iter ()
  loop
    Some arg = it.next () else break
    | arg is GenericArg::Lifetime _ =
      continue

    | arg is GenericArg::Type inner =
      shown.push (map_type krate inner variables self_text reached crate_name family)?
      continue
    return None
  | shown.is_empty () = Some head
  | _                 = Some $ format! \-> "{head}<{(.join ", " shown)}>"

type_head : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
type_head krate p reached crate_name family =
  | reached.iter ().find (\r -> r.0 == p.id) is Some found && is_type_item krate p.id =
    return Some $ named_in crate_name $ &found.1
  summary = (krate.paths.get (&p.id))?
  | summary.crate_id == 0 =
    return None
  whole = summary.path.join "::"
  | PRELUDE.contains (&whole.as_str ()) =
    return summary.path.last ().cloned ()
  ~(family.iter ().find (\f -> f.0 == whole)).map (\f -> f.1.clone ())
```

`is_primitive_for` is true for an impl on a primitive type, and for the slice primitive an
impl on `[T]` (`is_generic_slice`); an impl on `[u8]` is not a row of every slice. The four
functions after it classify the item an id names.

```voltaic
pub(crate) is_primitive_for : &Crate -> Id -> &Type -> bool
is_primitive_for krate owner for_ =
  Some item = krate.index.get (&owner) else return owner == SLICE_ANY && is_generic_slice for_
  | &item.inner is ItemEnum::Primitive p && for_ is Type::Primitive named = p.name == *named
  | &item.inner is ItemEnum::Primitive p && p.name == "slice"             = is_generic_slice for_
  | _                                                                     = false

pub(crate) is_generic_slice : &Type -> bool
is_generic_slice (Type::Slice inner) = inner.as_ref () is Type::Generic _
is_generic_slice _ = false

is_type_item : &Crate -> Id -> bool
is_type_item krate id = (krate.index.get (&id)).is_some_and (\i -> is_type_kind $ &i.inner)

is_trait_item : &Crate -> Id -> bool
is_trait_item krate id = (krate.index.get (&id)).is_some_and (\i -> is_trait_kind $ &i.inner)

is_trait_kind : &ItemEnum -> bool
is_trait_kind (ItemEnum::Trait _) = true
is_trait_kind _ = false

is_type_kind : &ItemEnum -> bool
is_type_kind (ItemEnum::Struct _ or ItemEnum::Enum _ or ItemEnum::Union _ or ItemEnum::TypeAlias _) = true
is_type_kind _ = false
```

`FAMILY` is `core`, `alloc` and `std`, which are imported together and named under
`std`, and `HIDDEN` lists the modules of `std` that are not imported. `named_in` and
`canonical_std` write a path under its crate's name, or under `std` and bare when it is
in the prelude.

```voltaic
pub(crate) const FAMILY : &[&str] = &["core", "alloc", "std"]
pub(crate) const HIDDEN : &[&str] = &["std::arch::", "std::intrinsics::", "std::simd::", "std::os::", "std::assert_matches::", "std::autodiff::", "std::f16::", "std::f128::", "std::random::", "std::range::", "std::unsafe_binder::", "std::bstr::", "std::pat::", "std::profiling::", "std::panic::", "std::backtrace::"]

pub(crate) is_family : &str -> bool
is_family name = FAMILY.contains (&name)

named_in : &str -> &str -> String
named_in crate_name rel =
  | is_family crate_name = canonical_std rel
  | _                    = format! \-> "{crate_name}::{rel}"

pub(crate) canonical_std : &str -> String
canonical_std rel =
  whole = format! \-> "std::{rel}"
  | PRELUDE.contains (&whole.as_str ()) = ((rel.rsplit "::").next ().unwrap_or rel).to_string ()
  | _                                   = whole
```

`convert_family` converts the three crates as one: it maps every type and trait each
reaches to its `std` path, collects the provided trait methods of all three, and writes
the rows of every public item outside `HIDDEN`. `[T]`'s methods are rows of `slice`, from
`core`'s primitive and from the impls `alloc` adds to it with no primitive item of its own
(`loose_slice_impls`, read for `SLICE_ANY`), and `derefed` then gives them to `Vec`. The file is stamped with the toolchain's
version, which `std_version` turns into a word fit for a file name.

`provided_rows` also writes each provided method as a template a dependency's import
fills: `std::iter::Iterator.map provided core::iter::traits::iterator::Iterator schemes …`,
with `SELF_MARK` and `@Self::Item@` left in. The defining path is the key, because it is
what a dependency's rustdoc JSON names when one of its types implements the trait. A
reader of sidecars passes the line by, since its verb is neither `field` nor `method`
([#681](https://github.com/Industrial/voltaic/issues/681) item 2).

```voltaic
pub(crate) convert_family : &[Crate] -> Converted
convert_family krates =
  mut reachable : Vec (Vec (Id, String)) = Vec::new ()
  mut family : Vec (String, String)      = Vec::new ()
  mut it = krates.iter ()
  loop
    Some krate = it.next () else break
    mut reached : Vec (Id, String) = Vec::new ()
    visit krate krate.root "" "" 0 $ &mut reached
    mut it1 = reached.iter ()
    loop
      Some pair = it1.next () else break
      | !is_type_item krate pair.0 && !is_trait_item krate pair.0 =
        continue
      Some summary = krate.paths.get (&pair.0) else continue
      family.push (summary.path.join "::", canonical_std $ &pair.1)
    reachable.push reached
  mut provided : Vec Provided = Vec::new ()
  mut at0 = 0
  loop
    | !(at0 < krates.len ()) =
      break
    named = ((krates[at0].index.get (&krates[at0].root)).and_then (\i -> i.name.clone ())).unwrap_or_default ()
    provided.extend (provided_in (&krates[at0]) (reachable[at0].as_slice ()) (&named) $ family.as_slice ())
    at0 += 1
  mut rows : Vec String = Vec::new ()
  mut at = 0
  loop
    | !(at < krates.len ()) =
      break
    krate = &krates[at]
    name  = ((krate.index.get (&krate.root)).and_then (\i -> i.name.clone ())).unwrap_or_default ()
    mut it1 = reachable[at].iter ()
    loop
      Some pair = it1.next () else break
      Some item = krate.index.get (&pair.0) else continue
      shown =
        | &item.inner is ItemEnum::Primitive _ = pair.1.clone ()
        | _                                    = canonical_std $ &pair.1
      | HIDDEN.iter ().any (\h -> shown.starts_with h) =
        continue
      rows.extend (rows_of krate item (&shown) (reachable[at].as_slice ()) (&name) (family.as_slice (), provided.as_slice ()))
    loose = loose_slice_impls krate
    | !loose.is_empty () = rows.extend (impl_rows krate SLICE_ANY (loose.as_slice ()) "slice" (reachable[at].as_slice ()) (&name) (family.as_slice (), provided.as_slice ()))
    at += 1
  rows := derefed $ rows.as_slice ()
  rows.extend (provided_rows (provided.as_slice ()) $ family.as_slice ())
  rows.sort ()
  rows.dedup ()
  std      = krates.last ()
  version  = (std.and_then (\k -> k.crate_version.clone ())).unwrap_or_else (\-> "0.0.0".to_string ())
  stamp    = std_version $ &version
  mut text = voltaic_lattice::render_sidecar $ &voltaic_lattice::Sidecar::new ()
  text.push_str (&format! \-> "# imported from rustdoc JSON: core, alloc and std {stamp}, format {voltaic_driver::RUSTDOC_FORMAT}\n")
  mut it = rows.iter ()
  loop
    Some row = it.next () else break
    text.push_str row
    text.push '\n'
  Converted {
    name = "std".to_string (),
    version = stamp,
    text,
  }

pub(crate) const SLICE_ANY : Id = Id u32::MAX

provided_rows : &[Provided] -> &[(String, String)] -> Vec String
provided_rows provided family =
  mut rows = Vec::new ()
  mut it = provided.iter ()
  loop
    Some p = it.next () else break
    Some named = family.iter ().find (\f -> f.0 == p.0) else continue
    | HIDDEN.iter ().any (\h -> named.1.starts_with h) =
      continue

    | &p.2 is Some returned = rows.push (format! \-> "{named.1}.{p.1} provided {p.0} returns {returned}")
    | &p.3 is Some scheme   = rows.push (format! \-> "{named.1}.{p.1} provided {p.0} schemes {scheme}")
  rows

loose_slice_impls : &Crate -> Vec Id
loose_slice_impls krate =
  mut held : Vec Id = Vec::new ()
  mut it = krate.index.values ()
  loop
    Some item = it.next () else break
    | &item.inner is ItemEnum::Primitive p = held.extend (p.impls.iter ().cloned ())
  mut found = Vec::new ()
  mut it1 = krate.index.iter ()
  loop
    Some pair = it1.next () else break
    | &pair.1.inner is ItemEnum::Impl block && block.trait_.is_none () && is_generic_slice (&block.for_) && !held.contains pair.0 = found.push (*pair.0)
  found

pub(crate) std_version : &str -> String
std_version written =
  words : Vec String = ((written.split_whitespace ().take 2).map (\w -> (w.trim_matches (['(', ')'])).to_string ())).collect ()
  words.join "-"

test "a prelude type is written bare, and every other standard type under std"
  assert_eq! \-> canonical_std "string::String" \-> "String".to_string ()
  assert_eq! \-> canonical_std "vec::Vec" \-> "Vec".to_string ()
  assert_eq! \-> canonical_std "option::Option" \-> "Option".to_string ()
  assert_eq! \-> canonical_std "path::Path" \-> "std::path::Path".to_string ()
  assert_eq! \-> canonical_std "collections::HashMap" \-> "std::collections::HashMap".to_string ()

test "the standard library's version is a file-name word"
  assert_eq! \-> std_version "1.99.0-nightly (1a98b1e13 2026-08-07)" \-> "1.99.0-nightly-1a98b1e13".to_string ()
  assert_eq! \-> std_version "1.97.0" \-> "1.97.0".to_string ()

test "core, alloc and std are one family"
  assert! \-> is_family "core" && is_family "alloc" && is_family "std"
  assert! \-> !is_family "probe"
```

A dependency's JSON names the standard traits its types implement but not their provided
methods, so `std_traits` reads them from the imported standard library's file, which
writes each as a template under the trait's defining path. `convert` fills them for every
impl of that trait the way it fills the crate's own traits, so a dependency's iterator has
`map` and `filter`. `respelled` writes an `implements` row under the trait's `std` path,
which is the spelling Lattice's receiver table reads. Without a standard library file
neither happens ([#681](https://github.com/Industrial/voltaic/issues/681) item 2).

```voltaic
pub(crate) std_traits : &Path -> Vec (String, Provided)
std_traits target =
  mut found = Vec::new ()
  files     = voltaic_driver::std_sig_files target
  | files.len () != 1 =
    return found
  Ok text = std::fs::read_to_string $ &files[0] else return found
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    Some (head, rest) = line.split_once " provided " else continue
    Some (named, method) = head.rsplit_once '.' else continue
    Some (key, tail) = rest.split_once ' ' else continue
    Some (verb, template) = tail.split_once ' ' else continue
    | verb == "returns" = found.push (named.to_string (), (key.to_string (), method.to_string (), Some $ template.to_string (), None))
    | verb == "schemes" = found.push (named.to_string (), (key.to_string (), method.to_string (), None, Some $ template.to_string ()))
  found

pub(crate) respelled : &str -> &[(String, Provided)] -> String
respelled row std =
  | row.split_once " implements " is Some halves && std.iter ().find (\s -> s.1.0 == halves.1) is Some found = format! \-> "{halves.0} implements {found.0}"
  | _                                                                                                        = row.to_string ()
```
