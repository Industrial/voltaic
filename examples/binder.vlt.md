# Writing the generic parameters

`given <…>` writes a signature's generic parameter list as Rust text, and a `where` after
the signature writes its predicates. Without it the list is synthesised: a lowercase type
name is a type variable, and the parameters are declared in the order they first appear.
Each function here has a shape synthesis cannot reach. The rule is all or nothing per
signature: one with `given` gets no synthesised list, no `=>` bounds and no rewrite of its
types, so its lowercase names are ordinary Rust types.
[Doc 78](<../docs/78 - 84 - The Binder Escape Hatch.md>) is the design.

```voltaic
import std::fmt::Display
```

A const generic parameter. Synthesis would read the `N` in `[u8; N]` as a type.

```voltaic
first_of : given <const N: usize> [u8; N] -> u8
first_of xs = xs[0]
```

A bound whose trait has type arguments, which the `=>` clause cannot write.

```voltaic
shout : given <T: Into<String>> T -> String
shout x = x.into ()
```

A projection predicate, in a signature-position `where`.

```voltaic
total : given <I: IntoIterator<Item = u64>> I -> u64 where I::IntoIter: Clone
total xs = xs.into_iter ().sum ()
```

A relaxed bound, `?Sized`.

```voltaic
width : given <T: ?Sized> &T -> usize
width _ = 4
```

A parameter in a chosen order, `<U, T>`, where synthesis would take the order of first
appearance.

```voltaic
widen : given <U: From<T>, T> T -> U
widen x = x.into ()
```

A bound between two lifetimes.

```voltaic
longer : given <'a, 'b: 'a> &'a str -> &'b str -> usize
longer a b = a.len () + b.len ()
```

A higher-ranked bound.

```voltaic
trimmed : given <F> F -> String where for<'a> F: Fn(&'a str) -> &'a str
trimmed f = (f "  x  ").to_string ()
```

The binder on an instance head, for a blanket implementation: the generic list declares
the target's variable, which synthesis cannot see because it is the target's head.

```voltaic
class Describe
  describe : &Self -> String

instance given <T: Display> Describe T
  describe : &Self -> String
  describe it = format! \-> "<{it}>"

main : ()
main =
  bytes   = [7u8; 3]
  n : u64 = widen 5u32
  -- An array rather than a `vec!`: `[u64; 3]`'s `IntoIter` is `Clone`, which
  -- is what `total`'s predicate asks for, and plan 84 §10 records why the
  -- macro could not be used here.
  nums = [1u64, 2u64, 3u64]
  println! \-> "{(first_of bytes)}"
  println! \-> "{(shout "hi")}"
  println! \-> "{(total nums)}"
  println! \-> "{(width "abcd")}"
  println! \-> "{n}"
  println! \-> "{(longer "ab" "cde")}"
  println! \-> "{(trimmed str::trim)}"
  println! \-> "{(.describe (&9))}"
  ()
```
