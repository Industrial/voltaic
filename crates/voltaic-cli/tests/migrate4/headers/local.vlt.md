# An instance in a function body

A class and its instance declared inside a function body. The 4.0 block goes under the local
`data Shade`, in the same body, and `headers` reaches only the top level, so it refuses the
file as manual, naming the line, rather than leaving a header `VLT0118` refuses.

```voltaic
describe : i32 -> String
describe n =
  class Named
    name : &Self -> &'static str

  @derive Debug
  data Shade
    = Pale
    | Deep

  instance Named Shade
    name : &Self -> &'static str
    name it =
      | it is Deep = "deep"
      | _          = "pale"

  shade =
    | n > 5 = Deep
    | _     = Pale
  "{.name shade}"

main =
  print "{(describe 9)}"
```
