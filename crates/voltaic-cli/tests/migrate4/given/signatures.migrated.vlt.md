# The `given` binders the `given` rewrite retires

Each signature below carries a 3.x `given <…>`: a bound with a type argument, a `?Sized`,
a lifetime bound, a `const` length, an associated-type binding with a projection in the
`where`, and a bare parameter whose bound is in the `where` already. The rewrite writes
each with the spellings of [doc 141 §4.1](<../../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>),
and the Rust differs only in where the bounds sit.

```voltaic
shout : Into String t => t -> String
shout s = s.into ()

size : ?Sized t => &t -> usize
size t = std::mem::size_of_val t

longer : &'a str -> &'b str -> usize where 'b: 'a
longer a b = a.len () + b.len ()

first : [u8; N] -> u8
first xs = xs[0]

total : IntoIterator (Item = u64) i => i -> u64 where i::IntoIter: Clone
total xs = xs.into_iter ().sum ()

call : f -> String where for<'a> f: Fn(&'a str) -> &'a str
call f = (f "x").to_string ()

main : ()
main =
  println! \-> "{(shout "a")} {(size "abc")} {(longer "a" "bc")}"
  ()
```
