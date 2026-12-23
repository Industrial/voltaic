# Nesting too deep

Nesting deeper than the parser can hold is `VLT0109`, a diagnostic where it would
otherwise overflow the stack.

```voltaic
deep : ()
deep = ((((((((((((((((((((1))))))))))))))))))))
```
