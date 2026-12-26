# voltaic 2 signature sidecar — generated, do not edit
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
