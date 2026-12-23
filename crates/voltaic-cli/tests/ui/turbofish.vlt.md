# Rust's turbofish

Rust's turbofish has no Voltaic spelling: an ascription states the type instead, as
`docs/DECLINED.md` records.

```voltaic
bumped : &[u8] -> usize
bumped xs =
  ys = (xs.iter ().map (\x -> x + 1)).collect::<Vec<_>> ()
  ys.len ()

parsed : &str -> u32
parsed s =
  n = .parse::<u32> s
  n.unwrap_or 0

width : usize
width =
  size = std::mem::size_of::<u64> ()
  size
```
