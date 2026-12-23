# An unbalanced brace in a macro body

An unbalanced brace in a verbatim body is a `.vlt`-located error.

```voltaic
-- leaf: v2
view : Element
view = rsx! { div { "hello" }
```
