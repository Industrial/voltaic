# voltaic 2 signature sidecar — generated, do not edit
log : ?0 -> String -> () ! io @ it shared, __vlt_a1 shared
bump : ?3 -> u32 -> () ! mut it @ it shared, __vlt_a1 shared
log : Console -> String -> () ! io @ it shared, message shared
log : Prefixed -> String -> () ! io @ it shared, message shared
bump : Counter -> u32 -> () ! mut it @ it unique, n shared
greet : String -> () ! io needs Log @ name shared
visit : String -> () ! io + mut it needs Log, Tally @ name shared
visits : &[String] -> () ! io + mut it needs Log, Tally @ names shared
shout : String -> () ! io @ name shared
main : () ! io + mut it
Prefixed.prefix field
Counter.total field
Console.log method
Prefixed.log method
Counter.bump method
Log.log requires &self -> String -> ()
Tally.bump requires &mut self -> u32 -> ()
