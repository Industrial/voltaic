# deref_coercion

#773: a body whose type derefs to the written type is no `VLT1004`. Each arm
yields a `&String` against the signature's `&str`, which rustc coerces, so
Lattice reports nothing and the expected output is empty.

```voltaic
pub data Tag
  = Named String
  | Other String

pub label : &Tag -> &str
label t =
  | t is Tag.Named n = n
  | t is Tag.Other n = n
```
