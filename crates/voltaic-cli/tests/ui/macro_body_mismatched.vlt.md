# A macro body with mismatched brackets

A macro body is passed to Rust as written, but its brackets must still balance. The `}`
closes nothing open: `VLT0012`.

```voltaic
view : Element
view = rsx! { div ( "hello" } }
```
