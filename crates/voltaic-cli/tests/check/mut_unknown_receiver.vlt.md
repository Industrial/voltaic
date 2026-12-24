# mut_unknown_receiver

#518's fallback (doc 141 §4.2): `bump` is a method of a type defined in a `rust` block, so
Voltaic cannot see that it takes `&mut self`, and `c` is not made `mut`. rustc's `E0596`
is the verdict, on the call, with a help naming `@unique` and the method's signature.

```voltaic
rust """
  struct Counter {{ n: u32 }}
  impl Counter {{ fn bump(&mut self) {{ self.n += 1; }} fn get(&self) -> u32 {{ self.n }} }}
  fn counter() -> Counter {{ Counter {{ n: 0 }} }}
"""

main =
  c = counter ()
  c.bump ()
  print "{c.get ()}"
```
