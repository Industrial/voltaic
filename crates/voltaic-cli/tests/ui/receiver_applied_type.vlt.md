# A receiver pattern with a wrong type argument

A receiver pattern names a type with its variables and lifetimes, as in `(p Parser<'a>)`.
A type argument that is itself a type expression, such as `dyn Shape`, has no receiver
form.

```voltaic
first (s Box (dyn Shape)) = s.area ()
```
