# voltaic interface 1.0 — generated, do not edit
edition 4.0
transpile : &Path -> &str -> Result<String, Vec<Diagnostic>> ! fail Vec<Diagnostic> @ path owned, text owned
transpile_admitting : &[voltaic_diag::Code] -> &Path -> &str -> Result<String, Vec<Diagnostic>> ! fail Vec<Diagnostic> @ admitted shared, path owned, text owned
passed : Gate -> bool @ it shared
original_unreadable : Gate -> bool @ it shared
explain : Gate -> String @ it shared
gate : &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ path owned, original owned, migrated owned
gate_with : bool -> &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ strict shared, path shared, original shared, migrated shared
gate_recorded : &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ path owned, recorded owned, migrated owned
gate_recorded_with : bool -> &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ strict owned, path shared, recorded owned, migrated shared
recorded_view : &str -> &str -> String @ recorded shared, after shared
compare_with : bool -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ strict shared, before owned, after owned
kept_lines : &str -> Vec<(usize, String)> @ text shared
surviving_difference : &str -> &str -> Option<(usize, String, String)> ! none + mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ before shared, after shared
normalised : &str -> String ! mut current + mut depth + mut escaped + mut quoted + diverge @ text shared
ends_in_move : &[char] -> bool @ rest shared
close_paren : &mut Vec<char> -> &mut Vec<usize> -> () @ rest shared, stack shared
use_paths : &str -> Vec<String> ! mut current + mut depth + diverge @ text shared
split_top : &str -> Vec<String> ! mut current + mut depth @ text shared
compare : &str -> &str -> Gate ! mut i + diverge @ before shared, after shared
first_difference : &str -> &str -> Option<(usize, String, String)> ! none + mut i + diverge @ before shared, after shared
gate_alpha : &[(String, String)] -> &Path -> &str -> &str -> Gate ! mut at + mut depth + mut hashes + mut i + mut j + mut k + mut line + mut start + diverge @ renames shared, path shared, original shared, migrated shared
transpiled : &Path -> &str -> &str -> Result<(String, String), Gate> ! fail Gate @ path owned, original owned, migrated owned
transpiled_admitting : &[voltaic_diag::Code] -> &Path -> &str -> &str -> Result<(String, String), Gate> ! fail Gate @ admitted shared, path shared, original shared, migrated shared
alpha_identical : &[(String, String)] -> &str -> &str -> Gate ! mut at + mut depth + mut hashes + mut i + mut j + mut k + mut line + mut start + diverge @ renames shared, before shared, after shared
alpha_renamed : &[(String, String)] -> &str -> &str -> Gate ! mut at + mut depth + mut hashes + mut i + mut j + mut k + mut line + mut start + diverge @ renames shared, before shared, after shared
spelled_aligned : bool -> &[(String, String)] -> &str -> &str -> &[&str] -> &[&str] -> Gate ! mut at + mut depth + mut hashes + mut i + mut j + mut k + mut line + diverge @ searching shared, renames shared, before shared, after shared, was shared, now shared
significant : &[&'a str] -> Vec<(&'a str, usize, u8)> ! mut at + mut hashes + mut k + mut line + diverge @ tokens shared
shorthand_spelled : &[(String, String)] -> &[(&str, usize, u8)] -> &[(&str, usize, u8)] -> Vec<(String, usize, u8)> ! mut i + mut j + mut k + diverge @ renames shared, was shared, now shared
punned : &[(String, String)] -> &[&str] -> &[&str] -> usize -> usize -> Option<usize> ! none + mut k + diverge @ renames shared, was shared, now shared, i shared, j shared
code_tokens : &[&'a str] -> Vec<&str> ! mut hashes + mut k + diverge @ tokens shared
literal_end : &[&str] -> usize -> Option<usize> ! none + mut hashes + mut k + diverge @ tokens owned, k owned
line_end : &[&str] -> usize -> usize ! mut k + diverge @ tokens shared, from shared
block_end : &[&str] -> usize -> usize ! mut k + diverge @ tokens shared, from shared
string_end : &[&str] -> usize -> usize ! mut k + diverge @ tokens shared, from shared
raw_end : &[&str] -> usize -> Option<usize> ! none + mut hashes + mut k + diverge @ tokens shared, at shared
hashes_at : &[&str] -> usize -> usize -> bool @ tokens shared, from shared, hashes shared
char_end : &[&str] -> usize -> Option<usize> ! none + mut k + diverge @ tokens shared, at shared
unsound_renames : &[(String, String)] -> &[&str] -> Option<String> ! none @ renames shared, was shared
is_identifier : &str -> bool @ text shared
aligned_tokens : bool -> &[(String, String)] -> &str -> &str -> &[(String, usize, u8)] -> &[(&str, usize, u8)] -> Gate ! mut depth + mut i + mut k + diverge @ searching shared, renames shared, before shared, after shared, was_kept shared, now_kept shared
missed_use : &[(String, String)] -> &[&str] -> &[&str] -> &[u8] -> Option<usize> ! none + mut depth + mut i + mut k + diverge @ renames shared, was shared, now shared, kinds shared
unrenamed_after : &[&str] -> &[&str] -> &[u8] -> usize -> Option<usize> ! none + mut depth + mut k + diverge @ was shared, now shared, kinds shared, from shared
initialised : &[&str] -> &[u8] -> usize -> usize ! mut depth + mut k + diverge @ was shared, kinds shared, from shared
visible : &[&str] -> &[u8] -> usize -> bool @ tokens shared, kinds shared, at shared
qualified : &[&str] -> usize -> bool ! mut k + diverge @ tokens shared, at shared
binds : &[&str] -> usize -> bool ! mut k + diverge @ tokens shared, at shared
word_before : &[&str] -> usize -> String ! mut k + diverge @ tokens shared, at shared
following : &[&str] -> usize -> usize ! mut k + diverge @ tokens shared, at shared
rust_tokens : &str -> Vec<&str> ! mut start @ text shared
line_at : &[usize] -> usize -> usize @ lines shared, at shared
token_difference : &str -> &str -> usize -> usize -> Gate @ before shared, after shared, was_line owned, now_line shared
named_difference : (fn(&str, &str) -> bool ! e) -> &str -> &str -> Gate ! mut i + diverge + e @ accepts shared, before shared, after shared
item_set : &str -> &str -> Gate ! mut current @ before shared, after shared
rust_items : &str -> Vec<String> ! mut current @ text shared
bounds_hoisted : &str -> &str -> Gate ! mut current + mut depth + mut i + mut start + diverge @ before shared, after shared
hoisted : &str -> Vec<String> ! mut current + mut depth + mut i + mut start + diverge @ text shared
signature : &[String] -> usize -> &mut Vec<String> -> usize ! mut current + mut depth + mut i + diverge @ tokens shared, at shared, out shared
nesting : &[String] -> usize -> i32 @ tokens shared, i shared
matching_angle : &[String] -> usize -> usize ! mut depth + mut i + diverge @ tokens shared, open shared
clause_end : &[String] -> usize -> usize ! mut depth + mut i + diverge @ tokens shared, start shared
split_tokens : &[String] -> &str -> Vec<Vec<String>> ! mut current + mut depth + mut i + diverge @ tokens shared, separator shared
colon_at : &[String] -> Option<usize> ! none + mut depth + mut i + diverge @ tokens shared
bounds_of : &[String] -> &[String] -> Vec<String> ! mut current + mut depth + mut i + diverge @ name shared, bounds shared
apply : &Path -> &str -> Result<Gate, String> ! fail String + io + mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ path shared, migrated shared
differs_at : Gate -> usize @ verdict shared
wildcard_let : &str -> &str -> bool @ was shared, now shared
Gate.line field
Gate.was field
Gate.now field
Gate.side field
Gate.problems field
Gate.reason field
Gate.passed method
Gate.original_unreadable method
Gate.explain method
Side.Original variant 0
Side.Migrated variant 0
Gate.Identical variant 0
Gate.Differs variant 3
Gate.Unreadable variant 2
Gate.Refused variant 1
hash vh1:150fe32ace596bf3e1aa6b471c6dc2a57f1150e5f72cb47ced3b7921a61d2801 transpile
hash vh1:62d662e8cd15f803b08b64bca1b3b54b1a03a8b14e0c657fee0420e4163aee42 transpile_admitting
hash vh1:11df09033e188e1aee0715fdd8a9f594542f2adb4b15ecba9f0ba49d5a3f5e86 Side
hash vh1:4c096e75c1cc24a579dc45139766b73adf70e82b9230ded2d1133bbc3e0caffa Gate
hash vh1:0d55374537fd7fc2a970c45dfcd3c248170dd6b7ba4ac45e4f551428e3cdb972 Gate::passed
hash vh1:2784222812ad80c8978e68f423392af020df3390985f902f876c5c8118f24682 Gate::original_unreadable
hash vh1:3ab412a74bda3e3200e020083e9ce6b882d1c7e3220acf012b5bac26a9d7a892 Gate::explain
hash vh1:3a836046d47eee3214972e0d59ae7b0a4d14cf782a1668daa30d292d0c4586d7 gate
hash vh1:bf1a626a3f6a86a4c3b6a93e8d4bfbcce6155211963e6f872298da4f49eac8ef gate_with
hash vh1:cdf7be4cef613aa91c0d5b6b01c46eff74871376a9ae1894eae0301eb3c06543 gate_recorded
hash vh1:7a5f0e5f6c5b49764bb6a50df6c508bef6088a5236758d7ba8a789a97617a69d gate_recorded_with
hash vh1:d476b91e5513634376ce3bd1cec077a84f39ffe1983f49664a89ff254f639323 compare_with
hash vh1:62a6ff2522e467dfd2bcb11c756850d325b1a35b5176922e55edcf70425ea615 normalised
hash vh1:f142ca537b77484054fb18e60dbd360e8a2396c8e8732776fac207ee5c5f0d0a compare
hash vh1:99365f8d88a34f0cdbc03aaac27b1e6cd3235967da379b36b4cce6649b5df683 first_difference
hash vh1:4fa91c449a181cad0db041e873f3b4d8d4b1ef868c9c7ef36b2898f5eb44327b gate_alpha
hash vh1:9ef5c8f48e780010fea02b44fda4309641b29ac05727886b43dddb95de3c066d transpiled
hash vh1:bdbef82d1d1d20fc25b07cf67720358bc07b645beebf00e8afeb290df6bb7415 transpiled_admitting
hash vh1:08c372f2744e7ec50fbd568d2cf7101ef5d7e58cc10fded65ad215aae2210903 alpha_identical
hash vh1:c9847b3775418e221db31c660884dabcbc1c8a78d2904ed9758a779b2dbcd4f2 alpha_renamed
hash vh1:45fe91336db437f824d6a0ef7c4566881c1bcd67d56a50347a21f9e79f0def3e code_tokens
hash vh1:8278176b665da8e6af841146dd7ff73201acee4c6d72c12c3883a65b53951cad rust_tokens
hash vh1:f8e6d9a64ab01c8df942dc2403962202f237c0f82216ae3dae4feedbe2517c22 named_difference
hash vh1:d9c9c191c9520f10df2ea3f29c96c3e13204b140beefe54343ce0aad7dc39a0b item_set
hash vh1:6a488e432d731cd96f1dba0602d551b43ac215bec38f44eee260042f0e1b00e6 rust_items
hash vh1:39f06f828b41bbc65dc9b9d19bdd20ffb9bb4bdce844480e5d2401524449c090 bounds_hoisted
hash vh1:635d577a7ee258f0578be3cfe3e0d05729c17351076351e61b03e480a7de79d2 hoisted
hash vh1:99ecd9690ec5228e22419c9bc5bb88e6ace2619add4bceb31084717816721d27 apply
