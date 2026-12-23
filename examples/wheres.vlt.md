# `where` bindings

A function's `where` bindings may be written in any order: the emitter sorts them into
dependency order before the body, since Rust's `let`s are ordered. A `where` entry may
also be a function, and functions may call each other. The program prints from each case;
a wrong order is a rustc error, and a wrong sort a different number.
[Doc 55](<../docs/55 - 61 - Where Independence.md>) is the design.

`area` writes its two bindings in the order Rust cannot take.

```voltaic
area : f64 -> f64
area w = scaled
  where
    scaled = base * 2.0
    base   = w * w
```

A three-binding chain, written backwards.

```voltaic
chain : u64 -> u64
chain n = c
  where
    c = b + 1
    b = a + 1
    a = n * 2
```

A `where` entry can be a function, declared as at module scope with a signature line and
equations. Its signature is required. `even` and `odd` call each other.

```voltaic
parity : u64 -> bool
parity n = even n
  where
    even : u64 -> bool
    even 0 = true
    even k = odd $ k - 1
    odd : u64 -> bool
    odd 0 = false
    odd k = even $ k - 1
```

Functions need no ordering, since Rust accepts nested `fn` items in either order, so the
sort orders bindings and leaves functions where they are: `half` stays between `doubled`
and `trebled`.

```voltaic
mixed : u64 -> u64
mixed n = trebled
  where
    doubled = half n * 2
    half : u64 -> u64
    half k = k / 2
    trebled = doubled * 3
```

A reference to a parameter or to a module-scope name is not a dependency.

```voltaic
const OFFSET : u64 = 10

offsets : u64 -> u64
offsets n = total
  where
    total   = shifted + OFFSET
    shifted = n + OFFSET
```

A `where` after a multi-line body, at the body's indentation. The bindings are emitted
first, so none may depend on the statements above them.

```voltaic
clamped : u64 -> u64
clamped n =
  | n > ceiling =
    return ceiling
  n + margin
  where
    ceiling = 100
    margin  = 1

main : ()
main =
  println! \-> "{(area 3.0)}"
  println! \-> "{(chain 5)}"
  println! \-> "{(parity 4)}"
  println! \-> "{(parity 5)}"
  println! \-> "{(mixed 10)}"
  println! \-> "{(offsets 1)}"
  println! \-> "{(clamped 7)} {(clamped 500)}"
  ()
```
