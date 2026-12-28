# Lifting Rust to Voltaic

`voltaic-lift` is `voltaic lift`: Rust in, Voltaic out. It parses a Rust file with `syn`,
writes each item it can as Voltaic, keeps the rest as inline Rust, and then checks the
result by building it back to Rust in process and comparing the two. [`lift`](lift.vlt.md)
drives that loop; [`item`](item.vlt.md), [`impls`](impls.vlt.md), [`stmt`](stmt.vlt.md),
[`expr`](expr.vlt.md), [`pat`](pat.vlt.md) and [`ty`](ty.vlt.md) lift each kind of
syntax; [`idiom`](idiom.vlt.md) holds the idiomatic rewrites of `--idiomatic`;
[`text`](text.vlt.md) the source slicing and the record of what was kept; and
[`verify`](verify.vlt.md) the build and the comparison. This is the one crate whose library
links `syn`, so it stays out of the driver and the seed.
[Doc 129](<../../../docs/129 - 131 - Voltaic Lift.md>) is the design.

```voltaic
@!voltaic::propagate

module expr
module idiom
module impls
module item
module lift
module pat
module stmt
module text
module ty
module verify

pub import lift.{Lifted, lift, lift_as, lift_with}
pub import text.Hatch
```
