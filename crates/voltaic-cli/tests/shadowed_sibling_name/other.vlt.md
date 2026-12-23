# other

The sibling's `argument`, which returns a `Result`. It is public and must not be read as the callee in `mine.vlt.md`.

```voltaic
pub argument : &str -> Result usize String
argument s = Ok $ s.len ()
```
