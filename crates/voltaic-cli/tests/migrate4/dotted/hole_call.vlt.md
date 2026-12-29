# A path called in a string hole

`{String::from("inner")}` respelled as `{String.from("inner")}` would read as the retired
method-call syntax, so the rewrite opens a space before the bracket: `{String.from ("inner")}`
is the same call and the same Rust.

```voltaic
nested : String
nested = "outer {String::from("inner")} done"
```
