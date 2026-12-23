# Data declarations

`data` declares a struct or an enum, `newtype` a single-field tuple struct, and `type` an
alias. A constructor is in scope under its own name and applied by juxtaposition. Every
declared thing is used, because the program must compile with no rustc output, and a
declaration lowered to the wrong Rust shape does not compile at all.
[Doc 18 §2.4](<../docs/18 - Haskell.md>) specifies them; `record.vlt.md` has the record
struct.

`Event` has several constructors, so it is an `enum`, and the constructors are in scope
by name, which keeps the rows of `describe` a match.

```voltaic
@derive Debug
data Event
  = Click
  | Close
```

A single-field tuple struct, written both ways. `newtype` carries `#[repr(transparent)]`;
`data` promises nothing about layout and does not.
[Doc 47](<../docs/47 - 53 - Declaration Hygiene.md>) is the distinction.

```voltaic
newtype Meters = Meters f64

data Celsius f64
```

A unit struct: one constructor, named for the type, with no fields. It is a different Rust
shape from `Click`, a unit variant of an enum.

```voltaic
data Marker = Marker
```

An alias is already Rust.

```voltaic
type Depth = f64
```

A function matches on constructors by name.

```voltaic
describe : Event -> &'static str
describe Close = "close"
describe _     = "click"

depth : Meters -> Depth
depth m = m.0
```

The `data` struct's field is read by index, as the `newtype`'s is.

```voltaic
warmer : Celsius -> f64
warmer c = c.0 + 1.0
```

The marker has nothing to read, so it is used by being taken.

```voltaic
label : Marker -> &'static str
label _ = "marker"

main : ()
main =
  println! \-> "{(describe Close)}"
  println! \-> "{(describe Click)}"
  println! \-> "{(depth (Meters 5.0))}"
  println! \-> "{(depth (Meters 1.5))}"
  println! \-> "{(warmer (Celsius 20.0))}"
  println! \-> "{(label Marker)}"
  ()
```
