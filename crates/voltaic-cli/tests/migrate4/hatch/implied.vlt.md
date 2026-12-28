# A `static` whose type names `Mutex` with no import

[#708](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>):
nothing imports `Mutex`, so the compiler writes `use std::sync::Mutex;` because the
static's type names it bare. Moved into a `rust` block, the type is out of the
compiler's sight and the `use` is no longer written, so the Rust changes and the rewrite
must refuse the page rather than write it.

```voltaic
data Session
  n u32

static SESSION : Mutex (Option Session) = Mutex::new None

main : ()
main =
  guard = SESSION.lock ()
  println! \-> "{(guard.is_ok ())}"
  ()
```
