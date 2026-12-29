# voltaic interface 1.0 — generated, do not edit
edition 4.0
get : &[i64] -> usize -> i64 @ xs shared, i shared
get requires i < len xs
get requires i > 0
