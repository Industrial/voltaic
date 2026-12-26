# voltaic 2 signature sidecar — generated, do not edit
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
