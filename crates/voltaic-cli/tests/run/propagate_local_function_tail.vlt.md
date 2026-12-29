# propagate_local_function_tail

[#763](https://github.com/Industrial/voltaic/issues/763): the tail of a function a `where` defines is that function's result, as a top-level function's tail is, so a call there whose `Option` the local function returns keeps it and gets no `?` ([doc 140 §7.1](<../../../../docs/140 - 141 - What Is Implicit.md#71-the-40-spelling-q12>)).

```voltaic
halved : u8 -> Option u8
halved n =
  | n % 2 == 0 = Some $ n / 2
  | _          = None

quartered : u8 -> Option u8
quartered n = twice n
  where
    twice : u8 -> Option u8
    twice m = halved $ halved m

main =
  print "{(quartered 8) | ?} {(quartered 6) | ?}"
```
