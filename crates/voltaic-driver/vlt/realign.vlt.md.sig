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
hash vh1:82980d4d9f07798044d83bfc361a4361a67b759a31d1b92a4a0d40e33f050023 realign
