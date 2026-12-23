# The named bind

`do .method` is a block modifier: inside it, each `x <- e` row binds through the method the
modifier names, so `do .and_then` chains `Option`s and `do .flat_map` chains iterators. The
rows fold rightwards into nested closures, and the inner closures are `move`, because each
captures an outer binder and is returned past its frame. The final row is written by the
author, as `Some w` or `once (x, y)`: Voltaic adds no `pure`, so it chooses nothing about
the type. [Doc 80](<../docs/80 - 86 - The Named Bind.md>) is the design.

```voltaic
import std::iter::once
```

`and_then` over `Option`: two binds and a written final row.

```voltaic
first_word : &str -> Option (&str)
first_word s = do .and_then
  t <- Some $ s.trim ()
  w <- ~t.split_whitespace ().next ()
  Some w
```

`flat_map` over a range, which does not compile without the inner `move`. A comprehension
reaches this one shape too; `do` reaches any method.

```voltaic
grid : Vec (u64, u64)
grid = pairs.collect ()
  where
    pairs = do .flat_map
      x <- 1u64..3
      y <- 1u64..3
      once (x, y)
```

A user type with its own `and_then`, so nothing here depends on `std`.

```voltaic
@derive Debug Clone Copy
data Tally
  value u64

  -- Two shapes avoided here, both **pre-existing grammar gaps** that plan 86
  -- §10 records rather than closes, and that this file is the first in the
  -- corpus to come near:
  --
  -- - the parenthesised `(impl Fn(u64) -> Tally)` compiles identically and
  --   `grammar.js` reports `ERROR` on the `)` before the arrow;
  -- - `export` on a member whose signature contains an `Fn(…)` type also
  --   `ERROR`s, while the same member without `export` parses — isolated to
  --   four tokens by `tree-sitter parse` on a four-line file.
  --
  -- Unparenthesised and unexported is the corpus's form;
  -- `examples/bindings.vlt.md`'s `twice : impl Fn() -> u32 -> u32` is the
  -- precedent, and `and_then` needs no visibility because its only caller is
  -- in this file.
  and_then : Self -> impl Fn(u64) -> Tally -> Tally
  and_then f = f value

doubled : Tally
doubled = do .and_then
  n <- Tally {
    value = 5,
  }
  Tally {
    value = n * 2,
  }
```

A row with no binder sequences: it lowers to the same method with a discarded binder.

```voltaic
checked : Option u64
checked = do .and_then
  Some 1
  n <- Some 7
  Some $ n + 1
```

A single-row block emits one expression and no nesting.

```voltaic
lone : Option u64
lone = do .and_then
  Some 3

main : ()
main =
  println! \-> "{(first_word "  hello world  ") | ?}"
  println! \-> "{(.len grid)}"
  println! \-> "{doubled.value}"
  println! \-> "{checked | ?}"
  println! \-> "{lone | ?}"
  ()
```
