# voltaic interface 1.0 — generated, do not edit
edition 4.0
rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut now + mut rounds + diverge @ _path shared, text shared
pass : &str -> Result<String, Refusal> ! fail Refusal @ text shared
edit_of : &MacroScope -> &Expr -> &str -> Option<(usize, usize, String)> ! none @ scope shared, e shared, text shared
spaced_unit : &str -> &[Expr] -> usize -> Option<usize> ! none @ text shared, args shared, from shared
bare_callee : &MacroScope -> &Expr -> Option<String> ! none @ scope shared, callee shared
opens_a_body : &str -> usize -> bool @ text shared, end shared
indent_of : &str -> usize @ line shared
BANG_CALL : Rewrite
hash vh1:31860b62d849a84e55180bd8604c55fc37213bd2cd784b313b8f65d3a4cdfdb9 BANG_CALL
