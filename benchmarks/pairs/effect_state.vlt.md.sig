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
hash vh1:67ab689b0b34d23cf79b1fa9b9b3365d8c0e55cbf8bdaba4900e259de044b6aa counted
