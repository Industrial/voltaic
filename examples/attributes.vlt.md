# Attributes

A line that starts with `@` is a Rust attribute, copied through to the item below it:
`@derive Debug Clone` is `#[derive(Debug, Clone)]`, and `@!allow …` is an inner `#![…]`.
Every attribute here has an effect rustc would report the absence of, so the program
compiling with no output is the check that each one reached the right item.
[Doc 22](<../docs/22 - 18 - Attributes.md>) is the design.

```voltaic
@!allow clippy::needless_return
```

`@derive` written as an attribute.

```voltaic
@derive Debug Clone
data Point
  x f64
  y f64
```

On a `newtype` the derive comes first, then the `#[repr(transparent)]` the emitter adds,
then the struct.

```voltaic
@derive Debug Clone PartialEq
newtype Tally = Tally u32
```

The squared magnitude of a point. A doc comment, an attribute and the item are emitted in
source order.

```voltaic
@inline
magnitude : &Point -> f64
magnitude p = p.x * p.x + p.y * p.y
```

A lowercase `const` triggers rustc's `non_upper_case_globals` lint, which the attribute
allows.

```voltaic
@allow non_upper_case_globals
const threshold : f64 = 2.0
```

`Tally`'s derives are what let this compile: `PartialEq` for the comparison, `Debug` for
the formatting, and `Clone` for the copy.

```voltaic
counted : u32 -> String
counted n = "{Tally n == Tally 7} {.clone (Tally n) | ?}"
```

An attribute with a string argument.

```voltaic
@must_use "a magnitude is worth looking at"
scaled : &Point -> f64
scaled p = magnitude p * threshold
```

`@voltaic::opaque` keeps the definition `pub` in the Rust and leaves its line out of the
`.vlt.sig` sidecar. The emitter consumes it, since rustc refuses an unknown tool attribute.
[Doc 98](<../docs/98 - 100 - The Signature Sidecar.md>) describes the sidecar.

```voltaic
@voltaic::opaque
pub across : f64 -> f64 -> f64
across x y = x + y

main : ()
main =
  p = Point {
    x = 3.0,
    y = 4.0,
  }
  println! \-> "{(magnitude (&p))}"
  println! \-> "{(scaled (&p))}"
  println! \-> "{(counted 7)}"
  println! \-> "{(counted 3)}"
  println! \-> "{(across p.x p.y)}"
  ()
```
