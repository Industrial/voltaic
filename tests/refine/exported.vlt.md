# Refinements as a Kani contract

`voltaic build --kani` writes the refinements of a `pub` function as a Kani contract. A
refined parameter becomes `kani::requires`, a `where result` becomes `kani::ensures`, and
each exported function gets a `#[kani::proof_for_contract]` harness in a `#[cfg(kani)]`
module. Without the flag the generated Rust is what it always was, and a normal build
names nothing outside `core`, `alloc` and `std` either way.

```voltaic
pub clamp : u64 -> u64 -> u64 where result <= limit
clamp limit (x where x < 1000) =
  | x <= limit = x
  | _          = limit

pub remaining : u32 -> u32 -> u32 where result <= cap
remaining cap (spent where spent <= cap) = cap - spent

main : ()
main =
  println! \-> "{(clamp 5 7)} {(clamp 9 3)} {(remaining 10 4)}"
  ()
```
