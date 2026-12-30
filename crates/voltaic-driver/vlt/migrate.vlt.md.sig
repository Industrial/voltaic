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
hash vh1:bb66981452cced9c10e791564e0d8fa57add8ebfca9fc58ba8b6327eaf5c3290 transpile
hash vh1:af4daabc6e1432c1e5e23fe760244b442f1597ce27138d3be128fc98aef89810 transpile_admitting
hash vh1:11df09033e188e1aee0715fdd8a9f594542f2adb4b15ecba9f0ba49d5a3f5e86 Side
hash vh1:4c096e75c1cc24a579dc45139766b73adf70e82b9230ded2d1133bbc3e0caffa Gate
hash vh1:0d55374537fd7fc2a970c45dfcd3c248170dd6b7ba4ac45e4f551428e3cdb972 Gate::passed
hash vh1:2784222812ad80c8978e68f423392af020df3390985f902f876c5c8118f24682 Gate::original_unreadable
hash vh1:3ab412a74bda3e3200e020083e9ce6b882d1c7e3220acf012b5bac26a9d7a892 Gate::explain
hash vh1:ddf12e61fc9c457cb30424e23ecc590313346b389653abe6b0232bc1cfa262ba gate
hash vh1:40a57793be9bbe23dbf984109c367724b82b1f69aa2a3449f67d084ac467097f gate_with
hash vh1:bc189a823247a494ba4cee84e17fa2d4af1e6aa3161434b300b53382b0be87db gate_recorded
hash vh1:3bcc207b64d0eff1ec18d5111c0a9ab70544a208b14fb7708f16371ba0f099c1 gate_recorded_with
hash vh1:53b188a54cca2d83cdd71a8bb096dacdfb38e9c929eb6846f860ad49c8884e30 compare_with
hash vh1:14055488f6dcdc42304e479daa0d3912fd38ad683ad7204a201edbdf229d211b normalised
hash vh1:1102d9b055d3eac714f304c9d1ced0432a8d64e74075b934b090adc362b58b8b compare
hash vh1:10caabfa0cef483950d3b5ae6891b5690b43da700d1fb88fa452de206361cba8 first_difference
hash vh1:0fbf3a000f5209cd6671c050986ce5d249b860c0518930f4392a4779aa103c44 gate_alpha
hash vh1:c3690c3ea8c37c01caa944ff80b9ca0d6e374c11b1b3ae86af6d39f630d6a276 transpiled
hash vh1:559dffa02ac156c1f360a116bda95e34c229ca7346bc33a617dc83b4fbc8527f transpiled_admitting
hash vh1:f8db760ee11d8667290ffb329b7e23f19178d69a59d3c26bea3531babd71fdf6 alpha_identical
hash vh1:44a2cff24e8c606041e624c5c9ca3ffed0c34b0f15e0eb347ff346ca07b1eebd alpha_renamed
hash vh1:9dc3c43ba20407c14f0e6b5238bcc8c858ad80adae326c2bb569bfcf441ce560 code_tokens
hash vh1:8278176b665da8e6af841146dd7ff73201acee4c6d72c12c3883a65b53951cad rust_tokens
hash vh1:0353c84c9e873e664042c7edfeabe9d0cc6af7d2ad128e11f4d8011c2572462d named_difference
hash vh1:7760d647a3179926c0d1db2325569801690f68aabdd8c51169b3f1548b7e0016 item_set
hash vh1:6a488e432d731cd96f1dba0602d551b43ac215bec38f44eee260042f0e1b00e6 rust_items
hash vh1:2238816ac036e8508cf0895b3bf04af041173655cc8934ee2aa7945d72c0a4c3 bounds_hoisted
hash vh1:6332e849e226d1e524bc204983b883d1c20d8a8586b416b2a5ee2b07db5eb58f hoisted
hash vh1:88cfc41a5d998af40cef14b31de15726fc48eb119060694beddc9a627bbf4df7 apply
