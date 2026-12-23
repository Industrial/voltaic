# An `over` used as a value

VLT0127: an `over` in a value position.

`over` is an assignment through a path, so it is a statement and has no value to bind.
Bound, as here, it used to parse as a call to a function named `over` taking a field
selector, which emitted `over((|__vlt_1| __vlt_1.addr.city).to_uppercase, u)` and failed
in rustc far from the cause. It is refused where the author wrote it.

```voltaic
data Addr
  city String


data User
  addr Addr


shout : User -> User
shout u =
  f = over (.addr.city) .to_uppercase u
  f
```
