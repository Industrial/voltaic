# A lazy value at module scope

A parameterless binding marked `@lazy` becomes a `static` holding a
`std::sync::LazyLock`, and keeps the name its author wrote: a lower-case name gets
`#[allow(non_upper_case_globals)]` rather than a rename. A `static` must be `Sync`, which
is why module scope takes `LazyLock` and a local binding `LazyCell`. `sieving` is printed
once, on the first read, however many functions read the table afterwards.
[Doc 116](<../docs/116 - 118 - Opt-in Laziness.md>) is the design.

```voltaic
is_prime : u32 -> bool
is_prime n = (2..n).all (\d -> n % d != 0)

@lazy
primes : Vec u32
primes =
  println! \-> "sieving"
  found = (2..30).filter (\n -> is_prime $ *n)
  found.collect ()

below : u32 -> usize
below limit = primes.partition_point (\p -> *p < limit)

main : ()
main =
  println! \-> "nothing sieved yet"
  println! \-> "{(below 10)} primes below 10"
  println! \-> "{(below 20)} primes below 20"
  println! \-> "{(primes.len ())} primes below 30, the largest {(primes.last ()) | ?}"
  ()
```
