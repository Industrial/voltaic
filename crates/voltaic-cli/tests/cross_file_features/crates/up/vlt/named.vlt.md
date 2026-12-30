# named

A function over an open record, called from another file of this crate and from the
`down` crate with records this file has never seen. The trait it reads the field through
is published, and each caller implements it for its own records.

```voltaic
pub greet : &{ name String .. } -> String
greet r = format! \-> "hello, {r.name}"
```
