# voltaic interface 1.0 — generated, do not edit
edition 4.0
bounds_hoisted : &str -> &str -> Gate ! mut current + mut depth + mut i + mut k + diverge @ before shared, after shared
hoisted : &str -> Vec<String> ! mut current + mut depth + mut i + mut k + diverge @ text shared
signature : &[String] -> usize -> &mut Vec<String> -> usize ! mut current + mut depth + mut i + mut k + diverge @ tokens shared, at shared, out shared
published_before : &[String] -> bool ! mut k + diverge @ out shared
turbofished : &[String] -> &str -> bool @ tokens shared, name shared
token_is : &[String] -> usize -> &str -> bool @ tokens shared, k shared, text shared
nesting : &[String] -> usize -> i32 @ tokens shared, i shared
matching_angle : &[String] -> usize -> usize ! mut depth + mut i + diverge @ tokens shared, open shared
clause_end : &[String] -> usize -> usize ! mut depth + mut i + diverge @ tokens shared, start shared
split_tokens : &[String] -> &str -> Vec<Vec<String>> ! mut current + mut depth + mut i + diverge @ tokens shared, separator shared
colon_at : &[String] -> Option<usize> ! none + mut depth + mut i + diverge @ tokens shared
bounds_of : &[String] -> &[String] -> Vec<String> ! mut current + mut depth + mut i + diverge @ name shared, bounds shared
hash vh1:4380560573d2d003942c0ec266c78cabe620645f6d019d9dff147b3d0fdd5c58 bounds_hoisted
hash vh1:da56537ec0405952fdcdbf8340430dcbf5bc6b2585d442782675c547b895b5bf hoisted
