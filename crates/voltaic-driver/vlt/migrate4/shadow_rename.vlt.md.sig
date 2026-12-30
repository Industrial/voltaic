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
hash vh1:ee8f2d852f668bfba9f891fc6f9ac9b37561f1a485ec5490a949a1f40640641f SHADOW_RENAME
hash vh1:32e31001090beb6a4a968420debd3209e12f0a17ff98cc348a50122cb602e759 INNER_SHADOW_RENAME
hash vh1:441ae2f5c50e1c6add7332c4189f88a4086718029b474c4f344e417935daf84b shadow_rename
hash vh1:44a6587e522d7f1a7f2643db850b56b4d821cef1c6f4e59d6deb419e56ee19bc inner_rename
