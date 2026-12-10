# voltaic 2 signature sidecar — generated, do not edit
mode_of : &str -> &[voltaic_ast::Clause] -> Mode ! mut found + mut index @ name shared, clauses shared
binder_of : &str -> &str @ name shared
calls_on : &[voltaic_ast::Clause] -> Vec<(String, String, voltaic_ast::Span)> @ clauses shared
collect_calls_block : &Block -> &mut Vec<(String, String, voltaic_ast::Span)> -> () @ block shared, found shared
collect_calls : &Expr -> &mut Vec<(String, String, voltaic_ast::Span)> -> () @ e shared, found shared
demands_of : &[voltaic_ast::Clause] -> Vec<Demand> ! mut index @ clauses shared
walk_block : &Block -> &mut Vec<Demand> -> bool -> () ! mut index @ block shared, found shared, escaping shared
walk_expr : &Expr -> &mut Vec<Demand> -> bool -> () ! mut index @ e shared, found shared, escaping shared
is_method_ref : &Expr -> bool @ __vlt_a0 shared
root_name : &Expr -> Option<String> ! none @ __vlt_a0 shared
Demand.name field
Demand.mode field
Demand.span field
