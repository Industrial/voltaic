# resumable_nested

Doc 125 §3.1, run: a row that draws from another resumable function holds
that function's state enum in its own state and steps it, one inner step per
outer step, until it is `Done`. The outer block is still plain data: it is
stopped after every step, copied out as bytes and resumed, here with an
inner block half-run inside it.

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
instance Monad Quote
  pure a = a

  bind m f = f m

@voltaic::lowering resumable derives "Clone Copy Debug PartialEq"
instance Monad Order
  pure a = a

  bind m f = f m

price : u64 -> u64
price n = n * 3

quote : u64 -> Quote u64
quote count = do
  base <- price count
  taxed <- base + base / 10
  pure $ taxed + 1

order : u64 -> [u64; 2] -> Order u64
order count extras = do
  first <- quote count
  sum : u64 = first
  cursor = extras.into_iter!
  loop
    Some x = cursor.next! else break
    more <- quote x
    sum += more
  shipping <- price 2
  pure $ sum + shipping

finish : Order -> u64
finish start =
  state = start
  loop
    | state is Order.Done value =
      return value
    state = state.step!

main =
  extras : [u64; 2] = [1, 2]
  straight          = finish $ order 4 extras
  print "straight {straight}"
  stops : u64 = 0
  state       = order 4 extras
  loop
    | state is Order.Done value =
      print "resumed {value} after {stops} stops, same {(value == straight)}"
      break
    stored = through_bytes $ &state
    assert_eq stored state
    state = stored.step!
    stops += 1
  print "shapes differ {(Order.__VLT_SHAPE != Quote.__VLT_SHAPE)}"
```
