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
inner_rename : &Path -> &str -> Result<Option<Rewritten>, Refusal> ! fail Refusal + mut n + diverge @ path shared, text owned
inner_name : &str -> &[String] -> String ! mut n + diverge @ name shared, taken shared
placed : &str -> &str -> Vec<(Span, String)> -> String @ text shared, code shared, edits shared
line_starts : &str -> Vec<usize> @ text shared
line_of : &[usize] -> usize -> usize @ starts shared, offset shared
SHADOW_RENAME : Rewrite
INNER_SHADOW_RENAME : Rewrite
hash vh1:abda7a8a59733cf757524e8de3cd54005f921bc7010f514623b7c070e07d1184 SHADOW_RENAME
hash vh1:f54d224d2d66ba68a42bf0804225faa570032bb3c461a67081e18cbc052a206b INNER_SHADOW_RENAME
hash vh1:56144a463f94895f145ed29bdfba4be4ee8b0ac2e8a05940a0483fdf8d7ab175 shadow_rename
hash vh1:d21808b0a979de4db5efe28a943db89bebacf4d1cf5c1d0a21427d11a545b7a3 inner_rename
