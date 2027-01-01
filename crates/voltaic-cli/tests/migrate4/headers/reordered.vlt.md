# An instance after a member of its type

`Labelled::new` stands between the type and its `Display` instance. Moving the instance
under its type would put `fmt` above `new` in the Rust, which the gate refused as manual,
`keeps the impl order`
([#698](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#23-gate-shapes>)).
Since the owner's ruling of 2027-01-01 on #523 a top-level class block may stand anywhere
in the file that declares its type, so the rewrite deletes the word where the header stands
and the impls keep their order.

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
