# called

Issue #620: `double` takes an `i32` and is handed a `bool`. The conflict is
at the call, not at an ascription, and it is the program's own: `voltaic
sig` reports it as a contradiction, where it used to count it among the
obligations that are "a gap in Lattice".

```voltaic
double : i32 -> i32
double n = n * 2

called : bool -> i32
called flag = double flag
```
