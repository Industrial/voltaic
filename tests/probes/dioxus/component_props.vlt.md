# A component's prop name

A component whose prop name must survive: Dioxus reads `name`.

```voltaic
-- leaf: v5
@component
Hello : String -> Element
Hello name = greet name
```
