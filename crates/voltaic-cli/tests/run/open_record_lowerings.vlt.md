# open_record_lowerings

#143: both lowerings of an open record, each at two records. `tally` borrows
its record and becomes one generic over a field-access trait with two impls;
`title_of` moves a field out of a record it owns and is copied once per
record. `docs/COPY_SIZE.md` reports what each costs in Rust.

```voltaic
data Invoice
  label String
  lines u32
  total u64

data Ticket
  label String
  lines u32

tally : &{ label String lines u32 .. } -> String
tally r = format! \-> "{r.label}: {r.lines}"

title_of : { label String .. } -> String
title_of r = r.label

main : ()
main =
  invoice = Invoice {
    label = "invoice".to_string (),
    lines = 3,
    total = 120,
  }
  ticket = Ticket {
    label = "ticket".to_string (),
    lines = 1,
  }
  println! \-> "{(tally (&invoice))}"
  println! \-> "{(tally (&ticket))}"
  println! \-> "{(title_of invoice)} {(title_of ticket)}"
  ()
```
