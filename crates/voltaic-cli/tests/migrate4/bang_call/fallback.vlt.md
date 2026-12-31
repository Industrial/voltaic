# Calls the file does not define, and `.must`

`counter` is a function of a `rust` block, which Voltaic does not read, so it knows
`counter` neither as a function nor as a macro. A bare `counter!` is the call in Voltaic 4,
so `counter ()` is respelled. `.must` is the unwrap spelled as a field and becomes `.must!`.

```voltaic
rust """
  fn counter() -> u32 {{ 7 }}
"""

port : &str -> Result u16 String
port text = text.parse ().map_err (\e -> e.to_string ())

main : ()
main =
  a = counter ()
  b = (port "80").must
  println! \-> "{a} {b} {(port "81").must}"
  ()
```
