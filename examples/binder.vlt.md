# Writing the generic parameters

A signature's generic parameter list is synthesised: a lowercase type name is a type
variable, the parameters are declared in the order they first appear, and a bound is a
`=>` clause entry with the variable last. A `where` after the signature writes the
predicates a clause cannot: a lifetime bound, a projection, a higher-ranked bound. Each
function here has a shape the plain clause does not reach, and the Rust it becomes states
every parameter and bound. [Doc 141 §4.1](<../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)
is the 4.0 spelling, and [doc 78](<../docs/78 - 84 - The Binder Escape Hatch.md>) the
3.x `given` it replaced.

```voltaic
import std.fmt.Display
```

A const generic parameter. An upper-case name used as an array length is synthesised as a
`const N: usize`.

```voltaic
first_of : [u8; N] -> u8
first_of xs = xs[0]
```

A bound whose trait has type arguments, written after the trait's name.

```voltaic
shout : Into String t => t -> String
shout x = x.into!
```

An associated-type binding, and a projection predicate in a signature-position `where`.

```voltaic
total : IntoIterator (Item = u64) i => i -> u64 where i.IntoIter: Clone
total xs = xs.into_iter!.sum!
```

A relaxed bound, `?Sized`.

```voltaic
width : ?Sized t => &t -> usize
width _ = 4
```

A bound whose trait argument is another parameter.

```voltaic
widen : From t u => t -> u
widen x = x.into!
```

A bound between two lifetimes.

```voltaic
longer : &'a str -> &'b str -> usize where 'b: 'a
longer a b = a.len! + b.len!
```

A higher-ranked bound.

```voltaic
trimmed : f -> String where for<'a> f: Fn(&'a str) -> &'a str
trimmed f = (f "  x  ").to_string!
```

The binder on an instance head, for a blanket implementation: the generic list declares
the target's variable, which synthesis cannot see because it is the target's head. This
block keeps the 3.x `instance given` header: its 4.0 spelling, the top-level block
`Display t => Describe t`, drops the bound today (#782).

```voltaic
class Describe
  describe : &Self -> String

instance given <T: Display> Describe T
  describe : &Self -> String
  describe it = format "<{it}>"

main =
  bytes   = [7u8; 3]
  n : u64 = widen 5u32
  -- An array rather than a `vec!`: `[u64; 3]`'s `IntoIter` is `Clone`, which
  -- is what `total`'s predicate asks for, and plan 84 §10 records why the
  -- macro could not be used here.
  nums = [1u64, 2u64, 3u64]
  print "{(first_of bytes)}"
  print "{(shout "hi")}"
  print "{(total nums)}"
  print "{(width "abcd")}"
  print "{n}"
  print "{(longer "ab" "cde")}"
  print "{(trimmed str.trim)}"
  print "{(.describe (&9))}"
```
