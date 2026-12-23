# `@checked` with no contract

VLT0804: `@checked` turns an unproved contract into a run-time check, so on a function
that states no contract it would be a claim with nothing behind it.

```voltaic
@checked
doubled : u64 -> u64
doubled n = n * 2

main : ()
main =
  println! \-> "{(doubled 4)}"
  ()
```
