# `$` in a type

A `$` inside a field's type is not a type, and the parser reports where the declaration
stops making sense.

```voltaic
data Holder
  name $str
```
