# Receivers

`Self` in the first position of a class member's signature is the receiver, and the
borrow on it chooses between Rust's three forms: `Self` is `self`, `&Self` is `&self`, and
`&mut Self` is `&mut self`. A member with no `Self` in the first position is an associated
function, reached through the type. `class.vlt.md` has the ordinary shape; this file has a
superclass, all three receivers, an associated function, and a class with a parameter of
its own. [Doc 61](<../docs/61 - 67 - The Marked Receiver.md>) is the design.

```voltaic
import std::fmt::Debug

newtype Meters = Meters f64

@derive Debug
data Counter
  value u32

  Tally
    current : u32
    current = value

    bump : ()
    bump =
      value += 1
      ()

    total : Self -> u32
    total = value

    plus : u32 -> u32
    plus n = value + n

    minus : u32 -> u32
    minus n = value - n

    label : String
    label = value.to_string ()
```

A superclass goes before the class's name, after `=>`. `plus` and `minus` both take the
receiver first in the signature; a call can put it last, `.minus 1 c`.

```voltaic
class Debug => Tally
  -- All three receivers, from the prefix on the marker and nothing else.
  current : &Self -> u32

  bump : &mut Self -> ()
  total : Self -> u32

  -- Two arguments with the receiver **first**, which is Rust's order.
  plus : &Self -> u32 -> u32

  -- The call puts the receiver **last**, which is the order plan 57's call
  -- reads: `.minus 1 c`. The signature still writes it first, as its type,
  -- so `plus` and `minus` both emit `fn …(&self, n: u32) -> u32`.
  minus : &Self -> u32 -> u32

  -- No receiver in the first position, so no receiver at all: an associated function,
  -- reached through the type rather than through a value.
  start : u32 -> Self

  -- A body that **applies** something to `self`, which is the one position
  -- plan 68 found unreachable: `starts_argument` listed every token that can
  -- begin a juxtaposed argument and `self` was not among them, so
  -- `.to_string self.label` stopped the application after `.to_string` and
  -- left `self.label` a stray expression. Every other `self` in this file is
  -- a whole body or an operand, which is why nothing caught it until a crate
  -- full of methods was ported.
  label : &Self -> String

Counter::start : u32 -> Self
Counter::start n = Counter {
  value = n,
}
```

A class with a parameter of its own, the shape of Rust's `From<T>`. The implementing type
is `Self`, so the names in the head are the trait's parameters.

```voltaic
class Scale t
  times : &Self -> t -> f64
```

Two instances for one type, differing in the argument. The last name in the head is the
implementing type, so it reads in the order of the `impl Scale<f64> for Meters` it
becomes. Which applies at a call is chosen by rustc from the argument's type.

```voltaic
instance Scale f64 Meters
  times : &Self -> f64 -> f64
  times it k = it.0 * k

instance Scale u32 Meters
  times : &Self -> u32 -> f64
  times it k = it.0 * f64::from k

main : ()
main =
  -- The associated function, through the type.
  mut c = Counter::start 3
  println! \-> "{(.current c)}"
  c.bump ()
  println! \-> "{(.current c)}"
  println! \-> "{(.plus 10 c)}"
  println! \-> "{(.minus 1 c)}"
  -- `total : Self -> u32` takes the receiver by value, so this is `c`'s last
  -- use and rustc is the one that knows it.
  println! \-> "{(.label (&c))}"
  println! \-> "{(.total c)}"
  m = Meters 4.0
  -- Which `Scale` impl applies is chosen by the argument's type, which is
  -- rustc's job and not Voltaic's — the ascription is what fixes it here.
  wide = 1.5 : f64
  println! \-> "{(.times wide m)}"
  narrow = 2 : u32
  println! \-> "{(.times narrow m)}"
  ()
```
