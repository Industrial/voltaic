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
hash vh1:c282b723bc8e1431b3d864a66825c8ee8dc445286ce49523ec7a7292977c677c transpile
hash vh1:bbece0527f83b785c575a0d7a179f3d5f2e76cf98877fe8d0187a4948c63d3f8 transpile_admitting
hash vh1:11df09033e188e1aee0715fdd8a9f594542f2adb4b15ecba9f0ba49d5a3f5e86 Side
hash vh1:4c096e75c1cc24a579dc45139766b73adf70e82b9230ded2d1133bbc3e0caffa Gate
hash vh1:0d55374537fd7fc2a970c45dfcd3c248170dd6b7ba4ac45e4f551428e3cdb972 Gate::passed
hash vh1:2784222812ad80c8978e68f423392af020df3390985f902f876c5c8118f24682 Gate::original_unreadable
hash vh1:3ab412a74bda3e3200e020083e9ce6b882d1c7e3220acf012b5bac26a9d7a892 Gate::explain
hash vh1:253004850f301342c8e066f7f676827e2907f1900ce10656ffb6501956e8fe84 gate
hash vh1:439a0b459a5987cc3185fcff5a8877448b95d787a90f36030c0928696fec7be4 gate_with
hash vh1:eb5896def554c707a66a546fe6e3548a164eed8bcbe9e5c34d80219e902fc1ab gate_recorded
hash vh1:f1308564bf1e0816a3345b9dc9818cc802947f5e7b47fd235e773204ddfa0431 gate_recorded_with
hash vh1:53b188a54cca2d83cdd71a8bb096dacdfb38e9c929eb6846f860ad49c8884e30 compare_with
hash vh1:14055488f6dcdc42304e479daa0d3912fd38ad683ad7204a201edbdf229d211b normalised
hash vh1:1102d9b055d3eac714f304c9d1ced0432a8d64e74075b934b090adc362b58b8b compare
hash vh1:10caabfa0cef483950d3b5ae6891b5690b43da700d1fb88fa452de206361cba8 first_difference
hash vh1:fd24d5bf248718489283e95814286c6da016b826af23132a4384c62186451ba7 gate_alpha
hash vh1:71fb1d640d8b19de6c36d698d8837e59d36485e60cdc650a6d980ac0875468ef transpiled
hash vh1:6d27929b9262d7ddb8754bc5a8ca04633a5323fb7199316452c8b8fc2da7a33d transpiled_admitting
hash vh1:f8db760ee11d8667290ffb329b7e23f19178d69a59d3c26bea3531babd71fdf6 alpha_identical
hash vh1:44a2cff24e8c606041e624c5c9ca3ffed0c34b0f15e0eb347ff346ca07b1eebd alpha_renamed
hash vh1:9dc3c43ba20407c14f0e6b5238bcc8c858ad80adae326c2bb569bfcf441ce560 code_tokens
hash vh1:8278176b665da8e6af841146dd7ff73201acee4c6d72c12c3883a65b53951cad rust_tokens
hash vh1:0353c84c9e873e664042c7edfeabe9d0cc6af7d2ad128e11f4d8011c2572462d named_difference
hash vh1:7760d647a3179926c0d1db2325569801690f68aabdd8c51169b3f1548b7e0016 item_set
hash vh1:6a488e432d731cd96f1dba0602d551b43ac215bec38f44eee260042f0e1b00e6 rust_items
hash vh1:2238816ac036e8508cf0895b3bf04af041173655cc8934ee2aa7945d72c0a4c3 bounds_hoisted
hash vh1:6332e849e226d1e524bc204983b883d1c20d8a8586b416b2a5ee2b07db5eb58f hoisted
hash vh1:33b9eb5410f8a4ec301a66ad56a12278be4ad90630ffbd4d2f5396ebce1c0bdc apply
