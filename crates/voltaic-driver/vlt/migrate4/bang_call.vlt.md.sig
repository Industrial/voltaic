# voltaic interface 1.0 — generated, do not edit
edition 4.0
rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut now + mut rounds + diverge @ _path shared, text shared
pass : &str -> Result<String, Refusal> ! fail Refusal @ text shared
cursor_edits : &Expr -> &str -> Vec<(usize, usize, String)> @ e shared, text shared
into_iter_unit : &str -> usize -> Option<(usize, usize, String)> ! none @ text shared, from shared
stepped : &str -> &str -> usize -> usize -> Option<(usize, usize, String)> ! none @ text shared, cursor shared, from shared, to shared
edit_of : &MacroScope -> &Expr -> &str -> Option<(usize, usize, String)> ! none @ scope shared, e shared, text shared
spaced_unit : &str -> &[Expr] -> usize -> Option<usize> ! none @ text shared, args shared, from shared
bare_callee : &MacroScope -> &Expr -> Option<String> ! none @ scope shared, callee shared
opens_a_body : &str -> usize -> bool @ text shared, end shared
indent_of : &str -> usize @ line shared
BANG_CALL : Rewrite
hash vh1:a6464c3574649f03600e0256185fb27f128893113ab3adf56f3e074316a74af4 BANG_CALL
