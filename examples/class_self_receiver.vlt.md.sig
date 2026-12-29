# voltaic interface 1.0 — generated, do not edit
edition 4.0
total : ?0 -> u32 @ it shared
bump : ?2 -> u32 -> () ! mut it @ it unique, __vlt_a1 shared
total : Tally -> u32 @ it shared
bump : Tally -> u32 -> () ! mut it @ it unique, k shared
main : () ! io + mut it
Tally.n field
Tally.total method
Tally.bump method
instance Counter Tally
Counter.total requires &self -> u32
Counter.bump requires &mut self -> u32 -> ()
