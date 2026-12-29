# voltaic interface 1.0 — generated, do not edit
edition 4.0
check : &mut Program -> &Report -> &Outcome -> Vec<Unresolved> @ program shared, report shared, outcome shared
walk_functions : &mut Program -> &Plan -> &[(String, Vec<(String, Row)>)] -> () @ program shared, plan shared, parameters shared
check_fn : &mut FnDecl -> &Plan -> &[(String, Vec<(String, Row)>)] -> () @ f shared, plan shared, parameters shared
check_site : &mut Expr -> &Plan -> () @ e shared, plan shared
refused_row : &Plan -> &Expr -> &[Qualifier] -> Row @ plan shared, element shared, qualifiers shared
refusal : Span -> String -> &str -> Unresolved @ span owned, shown owned, help shared
par_hints : &Path -> &str -> Vec<Span> @ path shared, source shared
par_hint_diagnostics : &Path -> &str -> Vec<voltaic_diag::Diagnostic> @ path shared, source shared
eligible : &Query -> &Program -> &[voltaic_lexer::Token] -> &ParCandidate -> bool ! mut ty + diverge @ query shared, program shared, tokens shared, candidate shared
drawn_names : &[voltaic_lexer::Token] -> &ParCandidate -> Vec<String> @ tokens shared, candidate shared
ident_text : &voltaic_lexer::TokenKind -> Option<&str> ! none @ __vlt_a0 shared
element_type : &Query -> &ParCandidate -> &[String] -> &Expr -> Option<Ty> ! none + mut ty + diverge @ query owned, candidate owned, drawn owned, e shared
compares : BinaryOp -> bool @ op shared
computes : BinaryOp -> bool @ op shared
drawn_type : &Query -> &ParCandidate -> &str -> Option<Ty> ! none @ query shared, candidate shared, name shared
binds_only : &voltaic_ast::Pattern -> &str -> bool @ __vlt_a0 shared, name shared
outside_type : &Query -> &ParCandidate -> &str -> Option<Ty> ! none @ query shared, candidate shared, name shared
called_type : &Query -> &ParCandidate -> &Expr -> Option<Ty> ! none + mut ty + diverge @ query shared, candidate shared, callee shared
captures_sendable : &Query -> &Program -> &[voltaic_lexer::Token] -> &ParCandidate -> &[String] -> bool ! diverge @ query shared, program shared, tokens shared, candidate shared, drawn shared
sendable : &Program -> &Ty -> usize -> bool ! diverge @ program shared, ty shared, depth shared
sendable_data : &Program -> &str -> usize -> bool ! diverge @ program shared, name shared, depth shared
data_of : &Item -> Option<&voltaic_ast::DataDecl> ! none @ __vlt_a0 shared
fields_sendable : &Program -> &voltaic_ast::ConstructorFields -> usize -> bool ! diverge @ program shared, __vlt_a1 shared, depth shared
sendable_text : &Program -> &str -> usize -> bool ! diverge @ program shared, text shared, depth shared
not_word_char : char -> bool @ c shared
trivial : &ParCandidate -> bool ! diverge @ candidate shared
small_qualifier : &Qualifier -> bool ! diverge @ q shared
no_call : &Expr -> bool ! diverge @ e shared
names_a_constructor : &Expr -> bool @ __vlt_a0 shared
small_source : &Expr -> bool ! diverge @ e shared
literal_bounds : &Expr -> &Expr -> bool @ low shared, high shared
literal_number : &Expr -> Option<u64> ! none @ e shared
PAR_HINT_MESSAGE : &str
PAR_HINT_HELP : &str
Plan.known field
Plan.parameters field
Plan.probing field
Plan.hinting field
Plan.refused field
Plan.candidates field
ParCandidate.element field
ParCandidate.qualifiers field
ParCandidate.span field
hash vh1:9db6d0243160308f2fa30993f0f77be3c212cb2534b95e9acbf13a42fbe42b9b Plan
hash vh1:841cb1543469ffdec6a82411d4f43b1b44b930f17ae28a376903d50a7261239f ParCandidate
hash vh1:bc6f7f2ed0db84041cccde96814f3bb427335472b17eb58f63e245ee4ab6d569 check
hash vh1:1187b0e1760dcb8f208def2119b268c3e9fa2d57679123c9b4d8c748e7a7f585 check_site
hash vh1:60f638fffe8e25d7569b4c21036755c27301db6df1264d37ce427aae6640036d PAR_HINT_MESSAGE
hash vh1:2aa2bc8fa2271a3f134e2994333a15dd3dc9d983aeed5529420750453602208d PAR_HINT_HELP
hash vh1:44097f72f191c3e334f1a96a09e36623c1e182728f3bda2b7051e0dca8b07339 par_hints
hash vh1:88dd0bed574646b3409e211f423529d924069e9c3292971beda374d05078fe6b par_hint_diagnostics
