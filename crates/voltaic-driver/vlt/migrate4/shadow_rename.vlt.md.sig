# voltaic 2 signature sidecar — generated, do not edit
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
