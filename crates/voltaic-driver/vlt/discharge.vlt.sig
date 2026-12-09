# voltaic 2 signature sidecar — generated, do not edit
discharge : &mut Program -> Vec<Unresolved> @ program owned
refusal : Span -> Code -> String -> Unresolved @ span owned, code owned, shown owned
known_in : &Program -> Vec<(String, bool)> @ program shared
rows_of : &[(String, bool)] -> Vec<(String, Row)> @ known shared
note : &Plan -> Span -> Code -> String -> () @ plan shared, span owned, code owned, text owned
discharge_site : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
lower_else : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
Plan.known field
Plan.found field
