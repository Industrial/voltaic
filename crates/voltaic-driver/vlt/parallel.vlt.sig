# voltaic 2 signature sidecar — generated, do not edit
check : &mut Program -> &Report -> &Outcome -> Vec<Unresolved> @ program shared, report shared, outcome shared
check_fn : &mut FnDecl -> &Plan -> &[(String, Vec<(String, Row)>)] -> () @ f shared, plan shared, parameters shared
check_site : &mut Expr -> &Plan -> () @ e shared, plan shared
refusal : Span -> String -> &str -> Unresolved @ span owned, shown owned, help shared
Plan.known field
Plan.parameters field
Plan.probing field
Plan.refused field
