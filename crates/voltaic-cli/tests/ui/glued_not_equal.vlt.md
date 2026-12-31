# glued_not_equal

#509, `VLT0173`. A `!` glued to a name is a call in Voltaic 4, so a reader sees `xs.len!`
in `xs.len!=0` before the `!=`. The lexer still reads `!=` there, which is why it is
refused rather than reinterpreted: written `xs.len != 0` it compares, as the spaced form on
the line below does, and written `xs.len! == 0` it calls
([doc 139 §6.5](<../../../../docs/139 - Voltaic 4 Tokens.md#65-diagnostics>)).

```voltaic
empty : Vec i32 -> bool
empty xs = xs.len!=0

full : Vec i32 -> bool
full xs = xs.len! != 0
```
