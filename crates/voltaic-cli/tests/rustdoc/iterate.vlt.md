# iterate

Every definition here is unsigned, and its only typed anchors are the standard
library's iterator methods (#623). `bytes` reaches `Vec.iter`, which is a method
of `[T]` that `Vec` has through `Deref`. `kept` goes through `Iterator::filter`,
a provided method whose result names its own closure, and then `Filter.next`,
whose `Item` is the projection `I::Item` read off `std::str::Chars`. `counted`
counts what `Iterator::map` returns, and `letters` is `String.chars`, also
through `Deref`, to `str`. `copied` goes through `Iterator::copied`, whose
`Copied.next` yields the `T` of an `Item` that is `&T`, the projection
`__vlt_Pointee` (#681). `paired` goes through `Iterator::zip`, whose `U::IntoIter` is
the projection `__vlt_IntoIter`, which an iterator answers with itself. With
std.imported in the cache each takes its type; without it each stays a hole.

```voltaic
bytes k = (String::new ()).into_bytes ().iter ().next ().unwrap_or k

kept k = ((String::new ()).chars ().filter (\c -> c.is_alphabetic ())).next ().unwrap_or k

counted k = ((String::new ()).chars ().map (\c -> c.len_utf8 ())).count () + k

letters k = (String::new ()).chars ().last ().unwrap_or k

copied k = (String::new ()).into_bytes ().iter ().copied ().next ().unwrap_or k

paired k = ((String::new ()).chars ().zip ((String::new ()).chars ())).next ().unwrap_or k
```
