# voltaic 2 signature sidecar — generated, do not edit
lower : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store owned, outcome owned
lower_site : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
literal_of : &Expr -> &Plan -> Option<(Span, String)> ! none @ e shared, plan shared
Plan.literals field
Plan.written field
Plan.refused field
