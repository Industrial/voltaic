# A typed tuple parameter

`\(a, b) : (i32, i32) -> a - b` has no 4.0 spelling: a typed parameter is bracketed and a
tuple parameter is a bare pattern (doc 139 §4.1), and the parser reads no bracketed typed
tuple. The rewrite refuses the file as manual.

```voltaic
typed : Vec (i32, i32) -> Vec i32
typed pairs = (pairs.into_iter ().map (\(a, b) : (i32, i32) -> a - b)).collect ()
```
