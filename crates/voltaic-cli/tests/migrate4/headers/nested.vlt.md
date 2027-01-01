# A block already under its type

[#700](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#43-over-the-whole-corpus-always>): `Shown`'s
`Display` block is the 4.0 spelling already, so `headers` leaves it where it is. It once
moved the `Display` block again, after the `Error` instance, and the Rust held the two
impls in another order. The `Error` instance has no members, and loses the word where it
stands, as the header `Error Shown` alone (#523).

```voltaic
import std::error::Error
import std::fmt::{Display, Formatter, Result}

@derive Debug
pub data Shown
  pub message String

  Display
    fmt : &Self -> &mut Formatter<'_> -> Result
    fmt it f = write f "{it.message}"

instance Error Shown
```
