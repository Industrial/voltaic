# voltaic 2 signature sidecar — generated, do not edit
total : ?0 -> u32 @ self shared
bump : ?2 -> u32 -> () ! mut self @ self shared, __vlt_a1 shared
total : Tally -> u32 @ self shared
bump : Tally -> u32 -> () ! mut self @ self unique, k shared
main : () ! io + mut self
Tally.n field
Tally.total method
Tally.bump method
Counter.total requires &self -> u32
Counter.bump requires &mut self -> u32 -> ()
