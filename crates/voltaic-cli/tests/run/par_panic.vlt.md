# par_panic

#154: a worker's panic reaches the caller with its own payload. The hook
prints each panic it sees, so the message appears once: re-raising with
`resume_unwind` does not panic a second time, where `.join ().unwrap ()`
would print a second message about an `Err` value.

```voltaic
checked : u32 -> u32
checked n =
  | n == 5 = panic! \-> "five is refused"
  | _      = n

all_checked : Vec u32
all_checked = par [checked n | n in 1..9]

main : ()
main =
  std::panic::set_hook $ Box::new $ \info -> println! \-> "panicked: {(info.payload_as_str ().unwrap_or "?")}"
  outcome = std::panic::catch_unwind $ \-> all_checked
  println! \-> "caught: {(outcome.is_err ())}"
  ()
```
