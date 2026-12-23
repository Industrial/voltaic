# voltaic 2 signature sidecar — generated, do not edit
bump : ?0 -> u32 -> () ! mut it @ it unique, __vlt_a1 shared
bump : Counter -> u32 -> () ! mut it @ it unique, n shared
visit : u32 -> () ! mut it needs Tally @ n shared
counted : u32 -> u32 ! mut it @ n shared
Counter.total field
Counter.bump method
Tally.bump requires &mut self -> u32 -> ()
