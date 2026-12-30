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
hash vh1:ec5f0f3674746f7435448948d8fe0b59bbb2eef9a5fd0d1c69186b468b4dcd15 BANG_CALL
