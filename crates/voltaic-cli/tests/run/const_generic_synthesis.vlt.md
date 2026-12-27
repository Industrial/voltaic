# const_generic_synthesis

#523 (doc 141 §4.1, Q6): `given` is retired, and what it spelled is written without it. An
`ALL_CAPS` name in an array length that names no constant in the file is a
`const N: usize` parameter. A bound with type arguments is a clause entry with the
variable last, `Into String t =>`; `?Sized t =>` relaxes `Sized`; and a lifetime bound or a
bound on a path goes in the signature's `where`, whose arrow bound names the `Fn` trait.
`WIDTH` is declared, so `padded` takes no parameter for it.

```voltaic
WIDTH : usize = 3

first : [u8; N] -> u8
first xs = xs[0]

padded : [u8; WIDTH] -> usize
padded xs = xs.len ()

shout : Into String t => t -> String
shout s = s.into ().to_uppercase ()

convert : From t u => t -> u
convert t = t.into ()

size : ?Sized t => &t -> usize
size t = std::mem::size_of_val t

longer : &'a str -> &'b str -> usize where 'b: 'a
longer a b = a.len () + b.len ()

total : IntoIterator (Item = u64) i => i -> u64 where i.IntoIter: Clone
total xs = xs.into_iter ().sum ()

call : f -> String where for<'a> f: &'a str -> &'a str
call f = (f "word").to_string ()

main =
  bytes      = [7u8, 8, 9, 10]
  three      = [1u8, 2, 3]
  wide : u64 = convert 5u32
  counts     = vec! \-> 1u64 \-> 2
  print "{first bytes} {padded three} {shout "hi"} {wide}"
  print "{size "four"} {longer "ab" "cde"} {total counts} {call (\s -> s)}"
```
