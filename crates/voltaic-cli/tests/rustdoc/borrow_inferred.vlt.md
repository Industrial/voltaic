# borrow_inferred

#514 against a dependency (doc 141 §6.6): `probe::total` takes `&[u8]` and `probe::parse`
takes `&str`, which only the dependency's imported signatures say. With them in the cache
the bare `bytes` and `text` are borrowed, `total(&bytes, …)` and `parse(&text)`, by deref
coercion from the `Vec` and the `String`; without them nothing says the parameters are
references, and the arguments are passed as written.

```voltaic
import probe::{parse, total}

counted : Vec u8 -> usize
counted bytes = total bytes ([0, 0, 0, 0])

named : String -> bool
named text = (parse text).is_some ()

pathed : String -> bool
pathed text = (probe::parse text).is_some ()
```
