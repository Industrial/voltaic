# Writing rustdoc types as Voltaic

[`sig_import`](sig_import.vlt.md) walks a crate's rustdoc JSON and decides which items
get rows; this module writes the types in those rows the way a `.vlt.sig` spells them. A
type that cannot be written makes its row absent rather than wrong. What is written and
what stays opaque is [doc 112 §3](<../../../docs/112 - 114 - Dependency Signatures.md#3-what-is-imported-and-what-is-opaque>).

```voltaic
import std.path.Path

import rustdoc_types.{Crate, Function, GenericArg, GenericArgs, GenericBound, GenericParamDefKind, Generics, Id, ItemEnum, Type, WherePredicate}

import crate.sig_import.{CLOSURES, Converted, LETTERS, Own, PRELUDE, Provided, derefed, impl_rows, provided_in, rows_of, visit}
```

`assoc_of` records what each associated type of an impl stands for, so a member's
signature can name it, starting from what `Self` stands for (`Own::of`).

```voltaic
pub(crate) assoc_of : &Crate -> &rustdoc_types.Impl -> &[String] -> Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Own
assoc_of krate block variables start reached crate_name family =
  mut own = start
  it = block.items.iter!
  loop
    Some member_id = it.next! else break
    | krate.index.get member_id is Some member and &member.inner is ItemEnum.AssocType { type_, .. } and type_ is Some ty and member.name.clone! is Some name and map_type krate ty variables own reached crate_name family is Some shown = own.assoc.push (name, shown)
  own
```

A closure argument is written as a function type. `bounds_of` and `bounds_on` collect
the bounds on an argument, from an `impl Trait` or a type parameter's bounds and `where`
clauses; `closure_of` picks the single `Fn`, `FnMut` or `FnOnce` bound among them, and
`arrow_text` writes its arguments and result
([doc 112 §11.1](<../../../docs/112 - 114 - Dependency Signatures.md#111-closure-arguments>)).

```voltaic
pub(crate) bounds_of : &Generics -> &Type -> Vec GenericBound
bounds_of _ (Type.ImplTrait bounds) = bounds.clone!
bounds_of generics (Type.Generic n) = bounds_on generics n
bounds_of _ _ = Vec.new!

pub(crate) bounds_on : &Generics -> &str -> Vec GenericBound
bounds_on generics name =
  found = Vec.new!
  it = generics.params.iter!
  loop
    Some param = it.next! else break
    | param.name == name and &param.kind is GenericParamDefKind.Type { bounds, .. } = found.extend (bounds.iter!.cloned!)
  it = generics.where_predicates.iter!
  loop
    Some predicate = it.next! else break
    | predicate is WherePredicate.BoundPredicate { type_, bounds, .. } and type_ is Type.Generic n and n == name = found.extend (bounds.iter!.cloned!)
  found

pub(crate) closure_of : &[GenericBound] -> Option (&GenericArgs)
closure_of bounds =
  called : Vec (Option (&GenericArgs)) = (bounds.iter!.filter_map (bound ->
    | bound is GenericBound.TraitBound { trait_, .. } and CLOSURES.contains (&(trait_.path.rsplit "::").next!.unwrap_or "") = Some trait_.args.as_deref!
    | _                                                                                                                     = None)).collect!
  | called.split_last! is Some (last, before) and not before.iter!.any (args -> args.is_some!) = *last
  | _                                                                                          = None

pub(crate) arrow_text : &Crate -> &GenericArgs -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
arrow_text krate called variables own reached crate_name family =
  | called is GenericArgs.Parenthesized { inputs, output } and output is Some returned and not inputs.is_empty! =
    parts : Vec String = Vec.new!
    it = inputs.iter!
    loop
      Some one = it.next! else break
      parts.push (map_type krate one variables own reached crate_name family)
    parts.push (map_type krate returned variables own reached crate_name family)
    Some $ format "({(.join " -> " parts)})"
  | _                                                                                                           = None
```

`is_from` recognises `From`, and `converted_from` writes the type a `From` impl converts
from. `trait_text` writes an implemented trait's name, and `is_for` and
`trait_reachable` decide whether an impl is on the item and its trait is one a caller
can name.

```voltaic
pub(crate) is_from : &Crate -> &rustdoc_types.Path -> bool
is_from krate named = (krate.paths.get (&named.id)).is_some_and (s -> s.path.join "::" == "core::convert::From" or s.path.join "::" == "std::convert::From")

pub(crate) converted_from : &Crate -> &rustdoc_types.Path -> &[(Id, String)] -> &str -> &[(String, String)] -> String
converted_from krate named reached crate_name family =
  | &named.args is Some written and written.as_ref! is GenericArgs.AngleBracketed { args, .. } and args.len! == 1 and &args[0] is GenericArg.Type source and map_type krate source (&[]) (&Own.default!) reached crate_name family is Some shown = shown
  | _                                                                                                                                                                                                                                            = "*".to_string!

pub(crate) trait_text : &Crate -> &rustdoc_types.Path -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
trait_text krate named reached crate_name family =
  | reached.iter!.find (r -> r.0 == named.id) is Some found = Some $ named_in crate_name $ &found.1
  | _                                                       =
    summary = krate.paths.get (&named.id)
    whole   = summary.path.join "::"
    | summary.crate_id == 0 = None
    | family.is_empty!      = Some whole
    | _                     = ~(family.iter!.find (f -> f.0 == whole)).map (f -> f.1.clone!)

pub(crate) is_for : Id -> &Type -> bool
is_for owner (Type.ResolvedPath p) = p.id == owner
is_for _ _ = false

pub(crate) trait_reachable : &Crate -> &rustdoc_types.Path -> &[(Id, String)] -> bool
trait_reachable krate named reached = not krate.index.contains_key (&named.id) or reached.iter!.any (r -> r.0 == named.id)
```

`variables_of` lists an item's type parameters and declines one with a const parameter.
`function_text` writes a function's signature, arguments then result, with the outer
impl's variables in scope; it declines an `async` or variadic function.

```voltaic
pub(crate) variables_of : &Generics -> Option (Vec String)
variables_of generics =
  | generics.params.iter!.any (p -> &p.kind is GenericParamDefKind.Const { .. }) = None
  | _                                                                            =
    found : Vec String = ((generics.params.iter!.filter (p -> &p.kind is GenericParamDefKind.Type { .. })).map (p -> p.name.clone!)).collect!
    Some found

pub(crate) function_text : &Crate -> &Function -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
function_text krate f outer self_text reached crate_name family =
  | f.header.is_async or f.sig.is_c_variadic = None
  | _                                        =
    own           = variables_of $ &f.generics
    mut variables = outer.to_vec!
    variables.extend own
    | variables.len! > LETTERS.len! = None
    | _                             =
      parts : Vec String = Vec.new!
      it = f.sig.inputs.iter!
      loop
        Some input = it.next! else break
        held = bounds_of (&f.generics) $ &input.1
        | closure_of held.as_slice! is Some called and arrow_text krate called variables.as_slice! self_text reached crate_name family is Some shown =
          parts.push shown
          ()
        | _                                                                                                                                          =
          parts.push (map_type krate (&input.1) variables.as_slice! self_text reached crate_name family)
          ()
      | parts.is_empty! = parts.push "()".to_string!
      returned =
        | &f.sig.output is Some ty = map_type krate ty variables.as_slice! self_text reached crate_name family
        | _                        = "()".to_string!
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
  | t is Type.Primitive p and p == "never"          = None
  | t is Type.Primitive p                           = Some $ p.clone!
  | t is Type.Generic n and n == "Self"             = self_text.text.clone!
  | t is Type.Generic n                             =
    at = variables.iter!.position (v -> v == n)
    Some $ LETTERS[at..at + 1].to_string!
  | t is Type.Tuple items                           =
    | items.is_empty! = Some $ "()".to_string!
    | items.len! == 1 = None
    | _               =
      shown : Vec String = Vec.new!
      it = items.iter!
      loop
        Some one = it.next! else break
        shown.push (map_type krate one variables self_text reached crate_name family)
      Some $ format "({(.join ", " shown)})"
  | t is Type.Slice inner                           =
    held = map_type krate inner variables self_text reached crate_name family
    Some $ format "[{held}]"
  | t is Type.Array { type_, len }                  =
    held = map_type krate type_ variables self_text reached crate_name family
    Some $ format "[{held}; {len}]"
  | t is Type.BorrowedRef { is_mutable, type_, .. } =
    held = map_type krate type_ variables self_text reached crate_name family
    | *is_mutable = Some $ format "&mut {held}"
    | _           = Some $ format "&{held}"
  | t is Type.ResolvedPath p                        = path_text krate p variables self_text reached crate_name family
  | t is Type.QualifiedPath { name, self_type, .. } =
    | self_type.as_ref! is Type.Generic n and n == "Self" = ~(self_text.assoc.iter!.find (a -> a.0 == *name)).map (a -> a.1.clone!)
    | _                                                   =
      | self_text.schemed and projection_head name is Some head and self_type.as_ref! is Type.Generic n =
        at = variables.iter!.position (v -> v == n)
        Some $ format "{head}<{(&LETTERS[at..at + 1])}>"
      | _                                                                                               = None
  | _                                               = None

projection_head : &str -> Option (&'static str)
projection_head name =
  | name == "Item"     = Some voltaic_lattice.PROJECTION
  | name == "IntoIter" = Some voltaic_lattice.INTO_ITER
  | _                  = None

path_text : &Crate -> &rustdoc_types.Path -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
path_text krate p variables self_text reached crate_name family =
  head = type_head krate p reached crate_name family
  | &p.args is Some written =
    | written.as_ref! is GenericArgs.AngleBracketed { args, constraints } and constraints.is_empty! and args.iter!.all (a -> a is GenericArg.Lifetime _ or GenericArg.Type _) =
      shown : Vec String = Vec.new!
      it = args.iter!
      loop
        Some arg = it.next! else break
        | arg is GenericArg.Type inner = shown.push (map_type krate inner variables self_text reached crate_name family)
      | shown.is_empty! = Some head
      | _               = Some $ format "{head}<{(.join ", " shown)}>"
    | _                                                                                                                                                                       = None
  | _                       = Some head

type_head : &Crate -> &rustdoc_types.Path -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
type_head krate p reached crate_name family =
  | reached.iter!.find (r -> r.0 == p.id) is Some found and is_type_item krate p.id = Some $ named_in crate_name $ &found.1
  | _                                                                               =
    summary = krate.paths.get (&p.id)
    | summary.crate_id == 0 = None
    | _                     =
      whole = summary.path.join "::"
      | PRELUDE.contains (&whole.as_str!) = summary.path.last!.cloned!
      | _                                 = ~(family.iter!.find (f -> f.0 == whole)).map (f -> f.1.clone!)
```

`is_primitive_for` is true for an impl on a primitive type, and for the slice primitive an
impl on `[T]` (`is_generic_slice`); an impl on `[u8]` is not a row of every slice. The four
functions after it classify the item an id names.

```voltaic
pub(crate) is_primitive_for : &Crate -> Id -> &Type -> bool
is_primitive_for krate owner for_ =
  | krate.index.get (&owner) is Some item =
    | &item.inner is ItemEnum.Primitive p and for_ is Type.Primitive named = p.name == *named
    | &item.inner is ItemEnum.Primitive p and p.name == "slice"            = is_generic_slice for_
    | _                                                                    = false
  | _                                     = owner == SLICE_ANY and is_generic_slice for_

pub(crate) is_generic_slice : &Type -> bool
is_generic_slice (Type.Slice inner) = inner.as_ref! is Type.Generic _
is_generic_slice _ = false

is_type_item : &Crate -> Id -> bool
is_type_item krate id = (krate.index.get (&id)).is_some_and (i -> is_type_kind $ &i.inner)

is_trait_item : &Crate -> Id -> bool
is_trait_item krate id = (krate.index.get (&id)).is_some_and (i -> is_trait_kind $ &i.inner)

is_trait_kind : &ItemEnum -> bool
is_trait_kind (ItemEnum.Trait _) = true
is_trait_kind _ = false

is_type_kind : &ItemEnum -> bool
is_type_kind (ItemEnum.Struct _ or ItemEnum.Enum _ or ItemEnum.Union _ or ItemEnum.TypeAlias _) = true
is_type_kind _ = false
```

`FAMILY` is `core`, `alloc` and `std`, which are imported together and named under
`std`, and `HIDDEN` lists the modules of `std` that are not imported. `named_in` and
`canonical_std` write a path under its crate's name, or under `std` and bare when it is
in the prelude.

```voltaic
pub(crate) FAMILY : &[&str] = &["core", "alloc", "std"]
pub(crate) HIDDEN : &[&str] = &["std::arch::", "std::intrinsics::", "std::simd::", "std::os::", "std::assert_matches::", "std::autodiff::", "std::f16::", "std::f128::", "std::random::", "std::range::", "std::unsafe_binder::", "std::bstr::", "std::pat::", "std::profiling::", "std::panic::", "std::backtrace::"]

pub(crate) is_family : &str -> bool
is_family name = FAMILY.contains (&name)

named_in : &str -> &str -> String
named_in crate_name rel =
  | is_family crate_name = canonical_std rel
  | _                    = format "{crate_name}::{rel}"

pub(crate) canonical_std : &str -> String
canonical_std rel =
  whole = format "std::{rel}"
  | PRELUDE.contains (&whole.as_str!) = ((rel.rsplit "::").next!.unwrap_or rel).to_string!
  | _                                 = whole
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
  reachable : Vec (Vec (Id, String)) = Vec.new!
  family : Vec (String, String)      = Vec.new!
  it = krates.iter!
  loop
    Some krate = it.next! else break
    mut reached : Vec (Id, String) = Vec.new!
    visit krate krate.root "" "" 0 $ &mut reached
    it1 = reached.iter!
    loop
      Some pair = it1.next! else break
      | not is_type_item krate pair.0 and not is_trait_item krate pair.0 = ()
      | krate.paths.get (&pair.0) is Some summary                        =
        family.push (summary.path.join "::", canonical_std $ &pair.1)
        ()
    reachable.push reached
  provided : Vec Provided = Vec.new!
  at0 = 0
  loop
    | not (at0 < krates.len!) =
      break
    named = ((krates[at0].index.get (&krates[at0].root)).and_then (i -> i.name.clone!)).unwrap_or_default!
    provided.extend (provided_in (&krates[at0]) reachable[at0].as_slice! (&named) $ family.as_slice!)
    at0 += 1
  rows : Vec String = Vec.new!
  at = 0
  loop
    | not (at < krates.len!) =
      break
    krate = &krates[at]
    name  = ((krate.index.get (&krate.root)).and_then (i -> i.name.clone!)).unwrap_or_default!
    it1 = reachable[at].iter!
    loop
      Some pair = it1.next! else break
      | krate.index.get (&pair.0) is Some item =
        shown =
          | &item.inner is ItemEnum.Primitive _ = pair.1.clone!
          | _                                   = canonical_std $ &pair.1
        | HIDDEN.iter!.any (h -> shown.starts_with h) = ()
        | _                                           =
          rows.extend (rows_of krate item (&shown) reachable[at].as_slice! (&name) (family.as_slice!, provided.as_slice!))
          ()
    loose = loose_slice_impls krate
    | not loose.is_empty! = rows.extend (impl_rows krate SLICE_ANY loose.as_slice! "slice" reachable[at].as_slice! (&name) (family.as_slice!, provided.as_slice!))
    at += 1
  mut rows = derefed $ rows.as_slice!
  rows.extend (provided_rows provided.as_slice! $ family.as_slice!)
  rows.sort!
  rows.dedup!
  std      = krates.last!
  version  = (std.and_then (k -> k.crate_version.clone!)).unwrap_or_else (-> "0.0.0".to_string!)
  stamp    = std_version $ &version
  mut text = voltaic_lattice.render_sidecar $ &voltaic_lattice.Sidecar.new!
  text.push_str (&format "# imported from rustdoc JSON: core, alloc and std {stamp}, format {voltaic_driver.RUSTDOC_FORMAT}\n")
  it = rows.iter!
  loop
    Some row = it.next! else break
    text.push_str row
    text.push '\n'
  Converted name: "std".to_string! version: stamp text: text

pub(crate) SLICE_ANY : Id = Id u32.MAX

provided_rows : &[Provided] -> &[(String, String)] -> Vec String
provided_rows provided family =
  rows = Vec.new!
  it = provided.iter!
  loop
    Some p = it.next! else break
    | family.iter!.find (f -> f.0 == p.0) is Some named =
      | HIDDEN.iter!.any (h -> named.1.starts_with h) = ()
      | &p.2 is Some returned                         = rows.push (format "{named.1}.{p.1} provided {p.0} returns {returned}")
      | &p.3 is Some scheme                           = rows.push (format "{named.1}.{p.1} provided {p.0} schemes {scheme}")
  rows

loose_slice_impls : &Crate -> Vec Id
loose_slice_impls krate =
  held : Vec Id = Vec.new!
  it = krate.index.values!
  loop
    Some item = it.next! else break
    | &item.inner is ItemEnum.Primitive p = held.extend (p.impls.iter!.cloned!)
  found = Vec.new!
  it1 = krate.index.iter!
  loop
    Some pair = it1.next! else break
    | &pair.1.inner is ItemEnum.Impl block and block.trait_.is_none! and is_generic_slice (&block.for_) and not held.contains pair.0 = found.push (*pair.0)
  found

pub(crate) std_version : &str -> String
std_version written =
  words : Vec String = ((written.split_whitespace!.take 2).map (w -> (w.trim_matches (['(', ')'])).to_string!)).collect!
  words.join "-"

test "a prelude type is written bare, and every other standard type under std"
  assert_eq (canonical_std "string::String") "String".to_string!
  assert_eq (canonical_std "vec::Vec") "Vec".to_string!
  assert_eq (canonical_std "option::Option") "Option".to_string!
  assert_eq (canonical_std "path::Path") "std::path::Path".to_string!
  assert_eq (canonical_std "collections::HashMap") "std::collections::HashMap".to_string!

test "the standard library's version is a file-name word"
  assert_eq (std_version "1.99.0-nightly (1a98b1e13 2026-08-07)") "1.99.0-nightly-1a98b1e13".to_string!
  assert_eq (std_version "1.97.0") "1.97.0".to_string!

test "core, alloc and std are one family"
  assert $ is_family "core" and is_family "alloc" and is_family "std"
  assert $ not is_family "probe"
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
  found = Vec.new!
  files = voltaic_driver.std_sig_files target
  | files.len! != 1 = found
  | _               =
    | (std.fs.read_to_string $ &files[0]) is Ok text =
      it = text.lines!
      loop
        Some line = it.next! else break
        | line.split_once " provided " is Some (head, rest) and head.rsplit_once '.' is Some (named, method) and rest.split_once ' ' is Some (key, tail) and tail.split_once ' ' is Some (verb, template) =
          | verb == "returns" = found.push (named.to_string!, (key.to_string!, method.to_string!, Some $ template.to_string!, None))
          | verb == "schemes" = found.push (named.to_string!, (key.to_string!, method.to_string!, None, Some $ template.to_string!))
      found
    | _                                              = found

pub(crate) respelled : &str -> &[(String, Provided)] -> String
respelled row std =
  | row.split_once " implements " is Some halves and std.iter!.find (s -> s.1.0 == halves.1) is Some found = format "{halves.0} implements {found.0}"
  | _                                                                                                      = row.to_string!
```
