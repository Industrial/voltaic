# The `given` binders the `given` rewrite retires

Each signature below carries a 3.x `given <…>`: a bound with a type argument, a `?Sized`,
a lifetime bound, a `const` length, an associated-type binding with a projection in the
`where`, and a bare parameter whose bound is in the `where` already. The rewrite writes
each with the spellings of [doc 141 §4.1](<../../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>),
and the Rust differs only in where the bounds sit.

```voltaic
shout : given <T: Into<String>> T -> String
shout s = s.into ()

size : given <T: ?Sized> &T -> usize
size t = std::mem::size_of_val t

longer : given <'a, 'b: 'a> &'a str -> &'b str -> usize
longer a b = a.len () + b.len ()

first : given <const N: usize> [u8; N] -> u8
first xs = xs[0]

total : given <I: IntoIterator<Item = u64>> I -> u64 where I::IntoIter: Clone
total xs = xs.into_iter ().sum ()

call : given <F> F -> String where for<'a> F: Fn(&'a str) -> &'a str
call f = (f "x").to_string ()

main : ()
main =
  println! \-> "{(shout "a")} {(size "abc")} {(longer "a" "bc")}"
  ()
```
