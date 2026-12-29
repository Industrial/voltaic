# voltaic interface 1.0 — generated, do not edit
edition 4.0
log : ?1 -> String -> () ! io @ it shared, __vlt_a1 shared
bump : ?4 -> u32 -> () ! mut it @ it unique, __vlt_a1 shared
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
instance Log Console
instance Log Prefixed
instance Tally Counter
Log.log requires &self -> String -> ()
Tally.bump requires &mut self -> u32 -> ()
