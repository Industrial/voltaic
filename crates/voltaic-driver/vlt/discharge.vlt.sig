# voltaic 2 signature sidecar — generated, do not edit
discharge : &mut Program -> &Declarations -> Vec<Unresolved> ! mut found @ program owned, declared owned
refusal : Span -> Code -> String -> Unresolved @ span owned, code owned, shown owned
STD_FAILS : &[&str]
STD_ABSENT : &[&str]
shape_of : &Ty -> u8 @ ty shared
methods_in : &Declarations -> Vec<(String, u8)> ! mut found @ declared shared
method_shape : &Plan -> &Expr -> Option<u8> ! none @ plan owned, e shared
known_in : &Program -> Vec<(String, bool)> @ program shared
rows_of : &[(String, bool)] -> Vec<(String, Row)> @ known shared
note : &Plan -> Span -> Code -> String -> () @ plan shared, span owned, code owned, text owned
discharge_site : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
lower_else : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
propagate : &mut Program -> Vec<Unresolved> @ program owned
fn_shape : &FnDecl -> u8 @ f shared
callee_name : &Expr -> Option<String> ! none @ e shared
propagate_site : &mut Expr -> &Propagation -> () ! mut ? @ e shared, plan shared
rewrite_site : &mut Expr -> &Propagation -> () ! mut ? @ e shared, plan shared
lift : &mut Expr -> &Propagation -> () ! mut ? @ operand shared, plan shared
note_not_admitted : &Propagation -> Span -> () @ plan shared, span owned
skips : &Expr -> Pass -> bool @ e owned, step shared
propagation_sites : &Program -> Vec<(usize, usize)> @ program owned
bare : &Expr -> &Expr @ e owned
fallible_here : &Expr -> &Propagation -> bool @ e shared, plan shared
report_site : &Expr -> &Propagation -> () @ e shared, plan shared
Plan.known field
Plan.methods field
Plan.found field
Propagation.known field
Propagation.admits field
Propagation.report field
Propagation.seen field
Propagation.covered field
Propagation.found field
