# voltaic 2 signature sidecar — generated, do not edit
total : ?0 -> u32 @ it shared
bump : ?2 -> u32 -> () ! mut it @ it shared, __vlt_a1 shared
total : Tally -> u32 @ it shared
bump : Tally -> u32 -> () ! mut it @ it unique, k shared
main : () ! io + mut it
Tally.n field
Tally.total method
Tally.bump method
Counter.total requires &self -> u32
Counter.bump requires &mut self -> u32 -> ()
