# generic_field

Issue #619: a field read off a generic record is typed at the record's
type arguments. `(boxed flag).inner` is a `bool`, not the declaration's `t`.

```voltaic
data Boxed
  inner t
  items (Vec t)
  apply fn(t) -> t

data Both l r

boxed : bool -> Boxed bool
boxed flag = Boxed {
  inner = flag,
  items = Vec::new (),
  apply = same,
}

same : bool -> bool
same flag = flag

both : u8 -> Both u8 char
both n = Both n 'x'

inner_of flag = (boxed flag).inner

items_of flag = (boxed flag).items

apply_of flag = (boxed flag).apply

second_of n = (both n).1

written : Boxed u8 -> u8
written held = held.inner
```
