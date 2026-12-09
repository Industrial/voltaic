# voltaic 2 signature sidecar — generated, do not edit
candidates : &Program -> Vec<(String, usize, Span)> @ program shared
eligible : &mut Program -> Vec<Span> @ program shared
tally_site : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
tally_mention : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
tally_call : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
owned_types : &Program -> Vec<String> @ program shared
borrowable : &str -> &[String] -> bool @ text shared, owned shared
mode_of : &[(String, Mode)] -> &str -> Mode @ modes shared, binder shared
apply : &mut Program -> Vec<(String, Vec<bool>)> -> () @ program shared, rows owned
is_borrow : &Expr -> bool @ e shared
borrow_site : &mut Expr -> &Sites -> () ! mut ? @ e shared, sites shared
Counts.names field
Counts.arities field
Counts.found field
Sites.rows field
