# An instance for a type this file does not declare

`Ledger` is declared in another file, so a block under it has nowhere to sit in this one.
Since [#530](<../../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)
its home is the top level, `instance` with the word deleted, and the rewrite deletes it
(#789, #793).

```voltaic
import crate::ledger::Ledger

instance std::fmt::Display Ledger
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "a ledger"
```
