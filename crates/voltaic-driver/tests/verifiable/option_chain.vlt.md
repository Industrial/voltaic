# The try operator over an option

`cell` and `doubled` chain the try operator on `Option` values. `verifiable.rs` checks each use is written as a `match` with an early `return`, and that no question mark is left in the lowered text, so this page names none.

```voltaic
pub data Table
  rows (Vec (Option u32))

pub cell : &Self -> usize -> Option u32
cell (it Table) line =
  at   = (line.checked_sub 1)?
  slot = (it.rows.get at)?
  *slot

pub doubled : &Self -> usize -> Option u32
doubled (it Table) line = (it.cell line)? .checked_mul 2
```
