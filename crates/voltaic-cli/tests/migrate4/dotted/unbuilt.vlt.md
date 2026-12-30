# A file that does not build alone

`Shape` is a class of another file whose sidecar this file cannot read, so the member
`scaled` has nothing to borrow a signature from and the file fails with `VLT0128` on its
own. `dotted` respells `String::from` all the same: the file's diagnostics are the same
before and after, so it is written and reported as review (#799).

```voltaic
import crate::shape::Shape

Shape u32
  scaled it k = k

pub named : String
named = String::from "a number"
```
