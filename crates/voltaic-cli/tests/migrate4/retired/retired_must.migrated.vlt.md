# The retired bare `.must`

`.must` unwraps, a call with no arguments, so Voltaic 4 writes it `.must!` (#509, Q7 of doc
138 §6.2). The bare spelling is `VLT0118`, and `voltaic migrate` appends the `!`.

```voltaic
port : &str -> Result u16 String
port text = text.parse!.map_err (e -> e.to_string!)

eighty : u16
eighty = (port "80").must!
```
