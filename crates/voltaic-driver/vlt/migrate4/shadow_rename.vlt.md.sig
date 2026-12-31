# voltaic interface 1.0 — generated, do not edit
edition 4.0
inner_only : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut n + diverge @ _path shared, text shared
rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut braces + mut n + mut owner + diverge @ _path shared, text shared
shadow_rename : &Path -> &str -> Option<(String, Vec<(String, String)>)> ! none + mut at + mut braces + mut n + mut owner + diverge @ path shared, text shared
renames : &mut [Item] -> &str -> (Vec<(Span, String)>, Vec<(String, String)>) ! mut at + mut braces + mut n + mut owner + diverge @ items shared, code shared
member_renames : &mut FnDecl -> &[String] -> &str -> &[(String, String)] -> (Vec<(Span, String)>, Vec<(String, String)>) ! mut at + mut braces + mut n + diverge @ f shared, fields shared, code shared, chosen shared
binder_edit : &(String, Span, &'static str) -> &str -> (Span, String) @ site shared, fresh shared
cursor_use : &str -> &(String, Span, &'static str) -> Option<Span> ! none @ code shared, site shared
token_uses : &str -> &str -> Span -> Vec<Span> ! mut at + mut braces + diverge @ code shared, name shared, within shared
fresh_name : &str -> &[String] -> String ! mut n + diverge @ name shared, taken shared
inner_rename : &Path -> &str -> bool -> Result<Option<Rewritten>, Refusal> ! fail Refusal + mut n + diverge @ path shared, text owned, binding_only shared
inner_name : &str -> &[String] -> String ! mut n + diverge @ name shared, taken shared
placed : &str -> &str -> Vec<(Span, String)> -> String @ text shared, code shared, edits shared
line_starts : &str -> Vec<usize> @ text shared
line_of : &[usize] -> usize -> usize @ starts shared, offset shared
assigning_bindings : &str -> usize @ text shared
SHADOW_RENAME : Rewrite
INNER_SHADOW_RENAME : Rewrite
hash vh1:39d467aee4de6987627beaa906edd03d4badd228c54e92ce0ab449d69fd6eaba SHADOW_RENAME
hash vh1:98b6431097029acd7b45b7eb493d68bbcaff0af67e2913106cb6f738e144dc6a INNER_SHADOW_RENAME
hash vh1:9ecba56ecce284dfa7ba431d419fe40e32d1ea148866341f70489aff9a662ad3 shadow_rename
hash vh1:342ba2a1cc0461fd92ebc0ea1d150284a4fc8835bcb8e254a73b2ca674acf51d inner_rename
hash vh1:85a0fd4f37789a88f6b04323a8a24aa32033eb456f43a00434acfcc66ef9e813 assigning_bindings
