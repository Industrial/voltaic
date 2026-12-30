# An attributed instance for a type this file declares

`Ledger` is declared here, so its instance would move under it, but the instance carries an
attribute, which a block under the type does not pass to its `impl` (doc 142 §6.4), so the
rewrite refuses the file as manual. The rewrites before it, `macro_call` and `dotted`, have
already changed it by then.

```voltaic
data Ledger
  total u32

@cfg test
instance std::fmt::Display Ledger
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "a ledger"
```
