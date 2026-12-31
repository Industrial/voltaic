# The retired `()` argument list after a bare name

A bare `name!` is a call of any name the compiler does not know to be a macro (#509, doc
139 §2.3), so `counter ()` on a function of a `rust` block is `VLT0118`, and
`voltaic migrate` respells it `counter!`.

```voltaic
rust """
  fn counter() -> u32 {{ 7 }}
"""

twice : u32
twice = counter () * 2
```
