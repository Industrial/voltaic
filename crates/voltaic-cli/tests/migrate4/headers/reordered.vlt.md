# An instance that moves above a member

`Labelled::new` stands between the type and its `Display` instance, so moving the
instance under its type would put `fmt` above `new` in the Rust. The items are the same,
but a crate's crossing needs its Rust byte for byte
([doc 142 §4.2](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>)),
so the `ItemSet` gate refuses the file as manual, `keeps the impl order`
([#698](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#23-gate-shapes>)).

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
