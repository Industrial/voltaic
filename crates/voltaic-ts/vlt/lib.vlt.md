# The TypeScript backend

`voltaic-ts` is `voltaic ts`: a third printer over the syntax tree, beside the Rust emitter
and the formatter. For the `data`, `type` and `const` declarations of a file it prints
TypeScript types, and for each type a guard function that checks an unknown JSON value
has that shape, in serde's default JSON encoding. [`printer`](printer.vlt.md) walks the
file, [`declaration`](declaration.vlt.md) prints one declaration,
[`shape`](shape.vlt.md) maps a Rust type to a TypeScript type and guard, and
[`value`](value.vlt.md) prints a constant's value.
[The TypeScript reference](<../../../docs/TYPESCRIPT.md>) is the user's description and
[doc 128](<../../../docs/128 - 130 - TypeScript Declarations.md>) the design.

```voltaic
@!voltaic::propagate

module declaration
module printer
module shape
module value

pub import printer.{HEADER, Outcome, PRELUDE, Printed, print}
```
