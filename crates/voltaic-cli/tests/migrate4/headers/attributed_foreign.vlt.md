# An attributed instance loses the word where it stands

`Ledger` is declared here, and its instance carries an attribute. The rewrite deletes the
word and leaves the block where it stands, attribute above it: a top-level class block may
stand anywhere in the file that declares its type (the owner's ruling of 2027-01-01 on
#523), and the parser reads it as the `instance` it was, attribute and all, so the `impl`
keeps its `#[cfg(test)]` and the Rust is byte for byte what it was. `attributed.vlt.md`,
whose `given` header has to move, is the case that stays manual.

```voltaic
data Ledger
  total u32

@cfg test
instance std::fmt::Display Ledger
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "a ledger"
```
