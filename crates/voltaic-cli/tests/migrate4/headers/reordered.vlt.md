# An instance that moves above a member

`Labelled::new` stands between the type and its `Display` instance, so moving the
instance under its type puts `fmt` above `new` in the sidecar as well as in the Rust. The
`ItemSet` gate reads both as sets
([doc 142 §2.3](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#23-gate-shapes>)),
so the new order is not a changed signature.

```voltaic
data Labelled
  label String

Labelled::new : &str -> Self
Labelled::new text = Labelled {
  label = text.to_string (),
}

instance std::fmt::Display Labelled
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "<{it.label}>"

main : ()
main =
  labelled = Labelled::new "x"
  println! \-> "{labelled}"
  ()
```
