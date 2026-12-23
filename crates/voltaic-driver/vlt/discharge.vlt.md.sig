# voltaic 2 signature sidecar — generated, do not edit
discharge : &mut Program -> &Declarations -> &Store -> &Outcome -> Vec<Unresolved> ! mut found @ program owned, declared owned, store owned, outcome owned
refusal : Span -> Code -> String -> Unresolved @ span owned, code owned, shown owned
STD_FAILS : &[&str]
CARRIER_METHODS : &[&str]
CHAIN_RESULT : &[&str]
CHAIN_OPTION : &[&str]
STD_ABSENT : &[&str]
typed_shapes : &Store -> &Outcome -> std::collections::BTreeMap<Span, u8> @ store shared, outcome shared
shape_of : &Ty -> u8 @ ty shared
methods_in : &Declarations -> Vec<(String, u8)> ! mut found @ declared shared
method_shape : &Plan -> &Expr -> Option<u8> ! none + diverge @ plan shared, e shared
known_with : &Program -> &Declarations -> Vec<(String, bool)> @ program shared, declared shared
methods_with : &Declarations -> Vec<(String, u8)> ! mut found @ declared shared
known_in : &Program -> Vec<(String, bool)> @ program shared
rows_of : &[(String, bool)] -> Vec<(String, Row)> @ known shared
note : &Plan -> Span -> Code -> String -> () @ plan shared, span owned, code owned, text owned
discharge_site : &mut Expr -> &Plan -> () ! mut ? + diverge @ e shared, plan shared
cheap : &Expr -> bool @ e shared
lower_else : &mut Expr -> &Plan -> () ! mut ? + diverge @ e shared, plan shared
propagate : &mut Program -> &Declarations -> Vec<Unresolved> ! mut ? + mut found + mut lift + diverge @ program shared, declared shared
walk_fns : &mut Program -> &Propagation -> () ! diverge @ program shared, plan shared
cover_tails : &FnDecl -> &Propagation -> () ! diverge @ f shared, plan shared
cover_tail_rows : &[Guard] -> &Propagation -> () ! diverge @ rows shared, plan shared
cover_tail_block : &Block -> &Propagation -> () ! diverge @ block shared, plan shared
cover_tail : &Expr -> &Propagation -> () ! diverge @ e shared, plan shared
opted_in : &Program -> bool @ program shared
fn_shape : &FnDecl -> u8 @ f shared
callee_name : &Expr -> Option<String> ! none @ e shared
propagate_site : &mut Expr -> &Propagation -> () ! mut ? + diverge @ e shared, plan shared
rewrite_site : &mut Expr -> &Propagation -> () ! mut ? @ e shared, plan shared
lift : &mut Expr -> &Propagation -> () ! mut ? @ operand shared, plan shared
note_not_admitted : &Propagation -> Span -> () @ plan shared, span owned
skips : &Expr -> Pass -> bool @ e owned, step shared
propagation_edits : &Program -> &Path -> Edits ! mut found + diverge @ program shared, from shared
bare : &Expr -> &Expr ! diverge @ e owned
method_want : &Propagation -> &str -> u8 @ plan shared, name shared
cover_source : &Expr -> Pass -> () ! diverge @ e shared, step shared
is_arith : &BinaryOp -> bool @ op shared
reifies : &UnaryOp -> &Propagation -> bool @ op shared, plan shared
reads_field : &Propagation -> &str -> bool @ plan shared, name shared
fallible_here : &Expr -> &Propagation -> bool @ e shared, plan shared
path_want : &Propagation -> &str -> u8 @ plan shared, text shared
report_site : &Expr -> &Propagation -> () ! diverge @ e shared, plan shared
is_call_form : &Expr -> bool @ __vlt_a0 shared
Plan.known field
Plan.methods field
Plan.typed field
Plan.found field
Propagation.known field
Propagation.methods field
Propagation.by_default field
Propagation.strict field
Propagation.lift field
Propagation.admits field
Propagation.report field
Propagation.seen field
Propagation.covered field
Propagation.tries field
Propagation.found field
Edits.marks field
Edits.drops field
