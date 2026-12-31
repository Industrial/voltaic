# bang_call_fallback

#509's fallback, flipped at refusal
([doc 139 §2.3](<../../../../docs/139 - Voltaic 4 Tokens.md#23-doc-138-44-the-split-is-not-needed>)).
`counter` and `seed` are defined in a `rust` block, which Voltaic does not read, so it
knows neither as a function nor as a macro, and a bare `counter!` is the call `counter()`.
A name Voltaic does know as a macro stays one: `line!` is in Rust's standard macro table
and emits `line!()`, and `loud!` is the `macro_rules!` of the same block.

```voltaic
rust """
  fn counter() -> u32 {{ 7 }}
  fn seed() -> u64 {{ 35 }}
  macro_rules! loud {{ () => {{ "LOUD" }} }}
"""

main =
  a = counter!
  b = seed! + 7
  print "{a} {b} {loud!} {(line! > 0)}"
```
