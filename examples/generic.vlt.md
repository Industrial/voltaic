# Generic signatures

A signature writes its type variables in lowercase and declares none of them: the generic
list is synthesised from the types, in order of first appearance, and the bound clause is
read off `=>`. A lowercase primitive such as `i32` is not a variable. `where` locals
follow the expression that uses them and are emitted before it, in dependency order. The
program prints from each function; a generic list in the wrong order is a rustc error.
[Doc 18 §2.2](<../docs/18 - Haskell.md>) specifies signatures.

`largest` is generic over `t`, bounded by `Ord`. Its `.unwrap ()` is what `VLT1001`
warns about, and `@voltaic::allow unwrap` allows it here.

```voltaic
@voltaic::allow unwrap
largest : Ord t => Option t -> t
largest xs = best
  where
    best = xs.into_iter ().max ().unwrap ()
```

Two variables, in order of first appearance. The second argument is discarded with `_`,
whose generated parameter name begins with an underscore, so rustc's unused-variable lint
is silent.

```voltaic
pick : t -> u -> t
pick a _ = a
```

A lifetime is a generic parameter too, and comes first in the list, as rustc requires.

```voltaic
first : &'a str -> &'a str
first s = s
```

No variables at all, so no generic list.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

rust """
  macro_rules! pair {{
      ($t:ty) => {{
          ($t, $t)
      }};
  }}
"""
```

An inline `rust` block declares a macro, and a lowercase name directly followed by `!` is
a macro in type position, not a type variable.

```voltaic
summed : pair![u8] -> u8
summed p = p.0 + p.1
```

`impl Trait` in the result, with a `move` closure that owns `n`, since it outlives the
call that built it. Without `move` this is rustc's `E0373`.

```voltaic
adder : i32 -> impl Fn(i32) -> i32
adder n = move \x -> x + n
```

`impl Trait` in a parameter: one unnamed generic parameter.

```voltaic
apply : impl Fn(i32) -> i32 -> i32 -> i32
apply f x = f x
```

A trait object: the same call through a vtable.

```voltaic
shown : &dyn std::fmt::Display -> String
shown d = d.to_string ()
```

Several `where` locals, which Rust needs before the expression that uses them.

```voltaic
area : f64 -> f64 -> f64
area w h = scaled
  where
    base   = w * h
    scaled = base * 2.0

main : ()
main =
  println! \-> "{(add 1 2)}"
  println! \-> "{(pick 7 "ignored")}"
  println! \-> "{(first "borrowed")}"
  println! \-> "{(area 3.0 4.0)}"
  println! \-> "{(largest (Some 3))}"
  println! \-> "{(summed (3, 4))}"
  println! \-> "{(apply (adder 2) 40)}"
  println! \-> "{(shown (&99))}"
  ()
```
