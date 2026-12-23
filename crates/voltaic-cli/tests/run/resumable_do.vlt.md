# resumable_do

Doc 125 §2, run: a resumable `do` is a state enum with one variant per bind,
holding the values live there, and a `step` that runs to the next bind. A
running block is data: here it is stopped after every step, its bytes are
copied out and read back, and the copy is resumed. Every stop gives the same
answer as running straight through.

```voltaic
rust """
  fn through_bytes<T: Copy>(value: &T) -> T {{
      let bytes: Vec<u8> = unsafe {{
          std::slice::from_raw_parts(value as *const T as *const u8, std::mem::size_of::<T>())
      }}
      .to_vec();
      unsafe {{ std::ptr::read_unaligned(bytes.as_ptr() as *const T) }}
  }}
"""

class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering resumable derives "Clone Copy Debug PartialEq"
instance Monad Checkout
  pure a = a

  bind m f = f m

price : u64 -> u64
price n = n * 3

taxed : u64 -> u64
taxed n = n + n / 10

checkout : u64 -> [u64; 3] -> Checkout u64
checkout count extras = do
  base <- price count
  total : u64 = base + 1
  | total > 10 =
    discounted <- taxed total
    println! \-> "discounted {discounted}"
  | _          = println! \-> "no discount"
  mut sum : u64 = 0
  mut cursor = extras.into_iter ()
  loop
    Some x = cursor.next () else break
    added <- price x
    sum += added
  rounded <- taxed $ total + sum
  pure $ rounded + base

finish : Checkout -> u64
finish start =
  mut state = start
  loop
    | state is Checkout::Done value =
      return value
    state := state.step ()

main : ()
main =
  extras : [u64; 3] = [1, 2, 3]
  straight          = finish $ checkout 4 extras
  println! \-> "straight {straight}"
  mut stops : u64 = 0
  mut state       = checkout 4 extras
  loop
    | state is Checkout::Done value =
      println! \-> "resumed {value} after {stops} stops, same {(value == straight)}"
      break
    stored = through_bytes $ &state
    assert_eq! \-> stored \-> state
    state := stored.step ()
    stops += 1
  println! \-> "shape {(Checkout::__VLT_SHAPE != 0)}"
  ()
```
