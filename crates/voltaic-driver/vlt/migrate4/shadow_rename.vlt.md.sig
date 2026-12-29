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
hash vh1:04cc159d55928b185291387941bd47e561236450e6ee1bcb59af03f5640f1a62 SHADOW_RENAME
hash vh1:adaa8b994c8a4a36096fcfc61acaaecdb12ab18d791d871fc1ffdf849f5271ab INNER_SHADOW_RENAME
hash vh1:56144a463f94895f145ed29bdfba4be4ee8b0ac2e8a05940a0483fdf8d7ab175 shadow_rename
hash vh1:87c5315ede3ded5d11918f4e2053c3ae90b08f8b6d6d05ade4b0c2066d86d3e8 inner_rename
