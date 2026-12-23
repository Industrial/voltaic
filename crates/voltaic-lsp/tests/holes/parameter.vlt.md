# parameter

With no local of the type, the parameter is offered before any function.

```voltaic
label : u64 -> String
label n = format! \-> "{n}"

shown : u64 -> bool -> String
shown count loud =
  | loud = label ?value
  | _    = "quiet".to_string ()
```
