# wrap

A wrapper another file derives through: one public field whose type is its own parameter.

```voltaic
import std::fmt::Display

pub data Shouted a = Shouted (pub a)

  Display a => Display
    fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
    fmt f = write! \-> f \-> "{(it.0.to_string ().to_uppercase ())}!"
```
