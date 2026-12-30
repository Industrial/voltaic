# voltaic interface 1.0 — generated, do not edit
edition 4.0
marks : &str -> Vec<Mark> @ text shared
agree : &[Mark] -> usize -> &[Mark] -> usize -> bool ! mut k + diverge @ old shared, i shared, new shared, j shared
resync : &[Mark] -> usize -> &[Mark] -> usize -> Option<(usize, usize)> ! none + mut k + mut skip_old + mut total + diverge @ old shared, i shared, new shared, j shared
shifted : &SourceMap -> Option<(usize, usize, usize)> -> Option<Origin> ! none @ map shared, entry shared
realign : &str -> &str -> &str -> Option<String> ! none + mut i + mut j + mut k + mut skip_old + mut total + diverge @ before shared, after shared, map shared
sample_before : &str
sample_after : &str
sample_map : &str
Mark.ch field
Mark.line field
Mark.col field
hash vh1:b42574370e1158d02ab6e41c972af82a266fe1ef51e7cdb178a07f417d67990b realign
