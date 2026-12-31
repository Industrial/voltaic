# An arrow typing a class's associated constant

Since #525 finished, a parenthesised arrow is lowered in a parameter, a result, a field, a
variant, a type argument, a local ascription, a module-scope value's type and a type alias
([doc 141 §6](<../../../../docs/141 - Names, Records and Declarations.md>)). A class's
associated `const` is not among them, so its arrow is still `VLT0136`, the one position
that reaches it. Write `fn (u8 -> u8)` to ask for the pointer.

```voltaic
class Has
  const HOOK : (u8 -> u8)
```
