# shout

Issue #628: `text` has no annotation and is only ever a method receiver,
so the call defers and Lattice knows neither the parameter nor the result.
The listing says `_` for both and the note says what `_` means; it used to
print `?0 -> ?2`, which reads like a free type variable.

```voltaic
shout text = text.to_uppercase ()
```
