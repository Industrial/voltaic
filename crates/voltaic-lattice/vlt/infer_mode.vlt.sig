# voltaic 2 signature sidecar — generated, do not edit
mode_of : &str -> &[voltaic_ast::Clause] -> Mode ! mut found + mut index + diverge @ name shared, clauses shared
binder_of : &str -> &str @ name shared
calls_on : &[voltaic_ast::Clause] -> Vec<(String, String, voltaic_ast::Span)> ! diverge @ clauses shared
reached_on : &[voltaic_ast::Clause] -> Vec<(String, Vec<String>, voltaic_ast::Span)> ! diverge @ clauses shared
collect_calls_block : &Block -> &mut Vec<(String, Vec<String>, voltaic_ast::Span)> -> () ! diverge @ block shared, found shared
collect_calls : &Expr -> &mut Vec<(String, Vec<String>, voltaic_ast::Span)> -> () ! diverge @ e shared, found shared
demands_of : &[voltaic_ast::Clause] -> Vec<Demand> ! mut index + diverge @ clauses shared
walk_block : &Block -> &mut Vec<Demand> -> bool -> () ! mut index + diverge @ block shared, found shared, escaping shared
walk_expr : &Expr -> &mut Vec<Demand> -> bool -> () ! mut index + diverge @ e shared, found shared, escaping shared
is_method_ref : &Expr -> bool @ __vlt_a0 shared
root_name : &Expr -> Option<String> ! none @ __vlt_a0 shared
root_path : &Expr -> Option<Vec<String>> ! none @ __vlt_a0 shared
INDEXED : &str
Demand.name field
Demand.mode field
Demand.span field
