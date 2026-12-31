# retired_bare_empty_call

#509, `VLT0118`, for a bare name. A bare `name!` is a call of any name the compiler does
not know to be a macro, so `counter!` calls a function defined in a `rust` block, and
`counter ()` is the retired spelling of the same call
([doc 139 §2.3](<../../../../docs/139 - Voltaic 4 Tokens.md#23-doc-138-44-the-split-is-not-needed>)).

```voltaic
rust """
  fn counter() -> u32 {{ 7 }}
"""

main =
  a = counter ()
  b = counter!
  print "{a} {b}"
```
