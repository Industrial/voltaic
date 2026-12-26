# par_rc

#528. A pure body whose elements are `Rc`: `Rc` is not `Send`, and it is not on the
known-sendable list, so the `par` hint `VLT1007` is withheld rather than offering a
program rustc would refuse
([doc 141 §8](<../../../../docs/141 - Names, Records and Declarations.md#8-528--par-as-a-hint-and-a-code-action>)).

```voltaic
import std::rc::Rc

wrapped : u64 -> Rc u64
wrapped n = Rc::new $ n * n

main =
  starts = [27, 97, 871] : Vec u64
  shared = [wrapped s | s in starts]
  print "{shared | ?}"
```
