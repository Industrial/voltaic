# Constants and statics

`const` and `static` declare module-scope values with a written type, after the same `:`
every other type uses. Rust allows no `let` at module scope, so these are the two kinds of
top-level binding that take a keyword. `const` before the parameters of a signature makes
a `const fn`. The program compiles with no rustc output, so a binding emitted with the
wrong keyword or without its type fails.
[Doc 21](<../docs/21 - 16 - Module-Scope Bindings.md>) is the design.

```voltaic
MAX : usize = 1024
```

`static` differs from `const` by its keyword alone.

```voltaic
rust """
  static GREETING: &'static str = "hello";
"""
```

A visibility marker goes before the keyword, as before every other declaration.

```voltaic
pub LIMIT : usize = 8

pub(crate) const SCALE : u32 = 3
```

`const` after the `:` marks a `const fn`. The emitter takes the marker off the parameter
types, since `const u32` is not a Rust type.

```voltaic
square : u32 -> u32
square n = n * n
```

A `const fn` can read a `const`.

```voltaic
scaled : u32 -> u32
scaled n = n * SCALE

main =
  print "{MAX}"
  print "{GREETING}"
  print "{LIMIT}"
  print "{(square 7)}"
  print "{(scaled 4)}"
```
