# Constructors

A `data` declaration's constructors are values with types: `Boxed` applied to its fields
gives a `Boxed a`. This module collects every constructor in a program, with the
prelude's `Some`, `Ok` and `Err` where the program does not declare its own, and builds
the type schemes that put them in scope
([doc 92 §14](<../../../docs/92 - 94 - The Lattice Crate.md#14-constructor-and-vector-results-industrialvoltaic585-2026-12-21>)).

```voltaic
@!voltaic::propagate

import crate::annotation
import crate::ty::Ty
```

A `Variant` is one constructor: its name, the type that owns it and that type's
generics, its field types, and its field labels when it is a record. `instantiate` gives
each generic a fresh hole and answers the owner applied to them, with the hole for each
generic by name.

```voltaic
@derive Debug Clone
pub(crate) data Variant
  pub(crate) name     String
  pub(crate) owner    String
  pub(crate) generics (Vec String)
  pub(crate) fields   (Vec Ty)
  pub(crate) labels   (Option (Vec String))

  pub(crate) instantiate : &mut crate::store::Store -> (Ty, Vec (String, Ty))
  instantiate store =
    mut variables = Vec::new ()
    mut each = generics.iter ()
    loop
      Some name_local = each.next () else break
      variables.push (name_local.clone (), store.fresh_hole ())
    shape = Ty::applied (&owner) ((variables.iter ().map (\v -> v.1.clone ())).collect ())
    (shape, variables)
```

`variants_of` reads the tuple and record constructors of every `data` item, then adds
the prelude's three constructors that the program does not declare itself.

```voltaic
pub(crate) variants_of : &Program -> Vec Variant
variants_of program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data d =
      mut it1 = d.constructors.iter ()
      loop
        Some c = it1.next () else break
        | &c.fields is ConstructorFields::Tuple every = found.push (Variant {
          name = c.name.text.clone (),
          owner = d.name.text.clone (),
          generics = d.generics.clone (),
          fields = (every.iter ().map annotation::read).collect (),
          labels = None,
        })

        | &c.fields is ConstructorFields::Record every = found.push (Variant {
          name = c.name.text.clone (),
          owner = d.name.text.clone (),
          generics = d.generics.clone (),
          fields = (every.iter ().map (\f -> annotation::read $ &f.ty)).collect (),
          labels = Some $ (every.iter ().map (\f -> f.name.text.clone ())).collect (),
        })
  prelude = [("Some", "Option", "T"), ("Ok", "Result", "T"), ("Err", "Result", "E")]
  mut it = prelude.into_iter ()
  loop
    Some held = it.next () else break
    | !declares_constructor program held.0 =
      generics =
        | held.1 == "Option" = vec! \-> "T".to_string ()
        | _                  = vec! \-> "T".to_string () \-> "E".to_string ()
      found.push (Variant {
        name = held.0.to_string (),
        owner = held.1.to_string (),
        generics,
        fields = vec! \-> Ty::named held.2,
        labels = None,
      })
  found
```

`constructor_schemes` makes a tuple constructor a function from its fields to its
owner, quantified over the owner's generics. It is in scope as `Owner::Name`, and also
as `Name` when no other constructor shares the name. Records, constructors of types with
a lifetime parameter, and `Option` and `Result`, whose constructors are typed elsewhere,
get no scheme.

```voltaic
pub(crate) constructor_schemes : &[Variant] -> &mut crate::store::Store -> Vec crate::scheme::Generic
constructor_schemes variants store =
  mut found = Vec::new ()
  mut it = variants.iter ()
  loop
    Some held = it.next () else break
    | held.labels.is_some () || held.generics.iter ().any (\g -> g.starts_with '\'') || held.owner == "Option" || held.owner == "Result" =
      continue
    variables : Vec (String, Ty) = (held.generics.iter ().map (\g -> (g.clone (), store.fresh_hole ()))).collect ()
    shape = Ty::applied (&held.owner) ((held.generics.iter ().map (\g -> Ty::named g)).collect ())
    body = crate::scheme::quantified (&crate::driver::arrow_of (held.fields.as_slice ()) (&shape)) (variables.as_slice ()) store
    scheme = crate::scheme::generalise (&body) (&[])
    found.push (format! \-> "{held.owner}::{held.name}", scheme.clone (), Vec::new ())
    | (variants.iter ().filter (\v -> v.name == held.name)).count () == 1 = found.push (held.name.clone (), scheme, Vec::new ())
  found
```

`variant_of` finds the tuple constructor a path names when it takes the given number of
fields, and `record_of` the record constructor a path names; both go through `named_by`,
which matches the last segment and, when there is one, the owning type before it
(`Self` matches any owner), and answers only an unambiguous match.
`declares_constructor` says whether the program declares a constructor of that name.

```voltaic
pub(crate) variant_of : &[Variant] -> &str -> usize -> Option Variant
variant_of variants path count =
  held = named_by variants path false
  | held.fields.len () != count =
    return None
  Some held

pub(crate) record_of : &[Variant] -> &str -> Option Variant
record_of variants path =
  held = named_by variants path true
  | held.generics.iter ().any (\g -> g.starts_with '\'') =
    return None
  Some held

named_by : &[Variant] -> &str -> bool -> Option Variant
named_by variants path record =
  pieces : Vec (&str) = (path.split "::").collect ()
  named = pieces.last ().copied ()?
  owner =
    | pieces.len () > 1 = Some pieces[pieces.len () - 2]
    | _                 = None
  matching : Vec (&Variant) = (variants.iter ().filter (\v -> v.name == named && v.labels.is_some () == record && owner.is_none_or (\o -> o == v.owner || o == "Self"))).collect ()
  | matching.len () != 1 =
    return None
  Some $ matching[0].clone ()

pub(crate) declares_constructor : &Program -> &str -> bool
declares_constructor program name = program.items.iter ().any (\item ->
  | item is Item::Data d = d.constructors.iter ().any (\c -> c.name.text == name)
  | _                    = false)
```
