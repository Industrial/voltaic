# A dotted head nothing names

`serde_jsn` is not a local, a module of this crate or a dependency, and the file has no
glob import that could have brought it in, so its dotted path is `VLT0503` (#512, doc 141
§1.6).

```voltaic
main =
  n : u32 = serde_jsn.from_str "1"
  print "{n}"
```
