# voltaic interface 1.0 — generated, do not edit
edition 4.0
bump : ?0 -> u32 -> () ! mut it @ it unique, __vlt_a1 shared
bump : Counter -> u32 -> () ! mut it @ it unique, n shared
visit : u32 -> () ! mut it needs Tally @ n shared
counted : u32 -> u32 ! mut it @ n shared
Counter.total field
Counter.bump method
instance Tally Counter
Tally.bump requires &mut self -> u32 -> ()
hash vh1:57bdc19b3559b02f6e511b805e13939a2662dda0ab9c2ae2444b6354bdec950c counted
