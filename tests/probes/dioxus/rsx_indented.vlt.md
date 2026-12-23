# An indented macro body

An indented body under `name!` becomes `name! { ... }`, comments kept.

```voltaic
-- leaf: v2
-- gap: G2
view : String -> Element
view name = rsx!
  div {
    // a Rust comment inside the body
    class: "card",
    "hello {name}"
  }
```
