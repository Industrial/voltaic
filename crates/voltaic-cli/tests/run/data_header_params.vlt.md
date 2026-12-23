# data_header_params

#557, run. Type parameters written in a `data` header, with no bounds,
are parameters and not a constructor of the type's own name. One written
constructor gives one variant, whatever its name and however many
parameters the header has.

```voltaic
@derive PartialEq
data Triple a e r = Three a e r

@derive PartialEq
data One a = One a

main : ()
main =
  first  = Three 1u8 2u16 3u32
  second = Three 1u8 2u16 3u32
  println! \-> "{first == second} {(One 4u64) == (One 4u64)}"
  ()
```
