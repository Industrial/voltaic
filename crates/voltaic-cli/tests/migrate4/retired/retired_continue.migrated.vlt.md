# The removed `continue`

`continue` is removed in Voltaic 4 (#526): the rest of the loop body goes under the
condition that lets it run. `VLT0118`, and `voltaic migrate --only continue` rewrites it.

```voltaic
odd_sum : Vec u32 -> u32
odd_sum xs =
  total = 0
  it = xs.into_iter!
  loop
    Some x = it.next! else break
    | x % 2 == 0 = ()
    | _          =
      total += x
  total
```
