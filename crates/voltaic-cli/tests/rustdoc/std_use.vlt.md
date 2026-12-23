# std_use

Every definition here is unsigned, and its only typed anchor is the standard
library (#45, leaf 45f): an associated function, a free function, and methods
of String, str, Vec and a type outside the prelude. `leading` goes through
three members of generic types, each read at its receiver's arguments:
`Vec<u8>`'s `into_iter`, the iterator's `next` and `Option`'s `unwrap_or`.
`letters` and `ending` go through `Iterator::count` and `Iterator::last`, which
no impl declares: they are provided by the trait, and the import gives them
to `std::str::Chars` (#623). With std.imported in the cache each one takes
its type; without it each stays a hole.

```voltaic
width k = (String::new ()).len () + k

count k = (String::new ()).as_str ().len () + k

nothing k = (Vec::new ()).is_empty () || k

read path = std::fs::read_to_string path

there name = (std::path::Path::new name).exists ()

leading k = (String::new ()).into_bytes ().into_iter ().next ().unwrap_or k

letters k = (String::new ()).as_str ().chars ().count () + k

ending k = (String::new ()).as_str ().chars ().last ().unwrap_or k
```
