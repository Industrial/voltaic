# voltaic interface 1.0 — generated, do not edit
edition 4.0
log : ?0 -> String -> () ! io @ it shared, __vlt_a1 shared
bump : ?3 -> u32 -> () @ it unique, __vlt_a1 shared
log : Console -> String -> () ! io @ it shared, message shared
greet : String -> () ! io needs Log @ name shared
visit : String -> () ! io needs Log, Tally @ name shared
visits : Vec<String> -> () ! io needs Log, Tally @ names shared
quiet : String -> () ! io @ name shared
shadowed : String -> () ! io @ name shared
Console.log method
instance Log Console
Log.log requires &self -> String -> ()
Tally.bump requires &mut self -> u32 -> ()
