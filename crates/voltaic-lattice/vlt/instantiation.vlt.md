# Instantiation sites

Two records the solve leaves behind for the driver. An `Instantiation` is a place where a
specialised class is used at a constructor, which the driver later rewrites into a copy for
that constructor ([doc 103 §3.1](<../../../docs/103 - 105 - Specialised Classes.md#31-lattice-answers-the-driver-rewrites-the-emitter-stays-dumb>)).
A `Use` is one call of a generic function, with what each of its type variables was
instantiated to there.

```voltaic
@!voltaic::propagate

import voltaic_ast.Span

import crate.ty.Ty
```

An `Instantiation` holds the span of the use and the constructor type it was used at.
`is_ground` is true when that type has settled to a named constructor other than the arrow,
which is the only case the driver can specialise.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Instantiation
  pub span        Span
  pub constructor Ty

  pub is_ground : bool
  is_ground =
    | &constructor is Ty.Con { name, .. } = name != crate.ty.ARROW and constructor.is_resolved!
    | _                                        = false
```

A `Use` names the generic function, the span of the call, and each type variable paired with
the type it took at that call.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Use
  pub function  String
  pub span      Span
  pub variables (Vec (String, Ty))
```

`at` builds an `Instantiation` from a span and a constructor; `Store::site` calls it while
constraints are generated, and the driver calls it again with the constructor resolved.

```voltaic
pub Instantiation.at : Span -> Ty -> Self
Instantiation.at span constructor = Instantiation span: span constructor: constructor
```
