# An instance for a type this file does not declare

`Ledger` is declared in another file, so a block under it has nowhere to sit in this one.
That is [#530](<../../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)'s
case, and the rewrite refuses the file as manual until then.

```voltaic
import crate::ledger::Ledger

instance std::fmt::Display Ledger
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "a ledger"
```
