# const_value

#521 (doc 140 §10.1): a module-scope value is written with its type and value on one line
and no `const`, and is emitted `const`. `LIMIT` is published and stays `pub const`;
`SCALED` calls `square`, which is itself inferred `const fn`.

```voltaic
MAX : usize = 1024

pub LIMIT : usize = 8

SCALED : u32 = square 4

square : u32 -> u32
square n = n * n

main =
  print "{MAX} {LIMIT} {SCALED}"
```
