# voltaic 2 signature sidecar — generated, do not edit
candidates : &Program -> Vec<(String, usize, Span)> @ program shared
eligible : &mut Program -> Vec<Span> @ program shared
tally_site : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
tally_mention : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
tally_call : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
owned_types : &Program -> Vec<String> @ program shared
borrowable : &str -> &[String] -> bool @ text shared, owned shared
mode_of : &[(String, Mode)] -> &str -> Mode @ modes shared, binder shared
apply : &mut Program -> Vec<(String, Vec<bool>)> -> () ! mut ? @ program shared, rows owned
held_of : &Item -> &[(String, Vec<bool>)] -> Vec<String> @ item shared, rows shared
is_held : &Expr -> &Sites -> bool @ e shared, sites shared
is_borrow : &Expr -> bool @ e shared
deref_in : &mut FnDecl -> &[String] -> () @ f shared, names shared
is_comparison : &BinaryOp -> bool @ op shared
deref_site : &mut Expr -> &[String] -> () ! mut ? @ e shared, names shared
deref_operand : &mut Expr -> &[String] -> () ! mut ? @ operand shared, names shared
borrow_site : &mut Expr -> &Sites -> () ! mut ? @ e shared, sites shared
Counts.names field
Counts.arities field
Counts.found field
Sites.rows field
Sites.held field
