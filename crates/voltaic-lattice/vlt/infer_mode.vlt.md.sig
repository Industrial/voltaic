# voltaic 2 signature sidecar — generated, do not edit
mode_of : &str -> &[voltaic_ast::Clause] -> Mode ! mut found + mut index + diverge @ name owned, clauses owned
mode_with : &str -> &[voltaic_ast::Clause] -> bool -> Mode ! mut found + mut index + diverge @ name shared, clauses shared, unit shared
binder_of : &str -> &str @ name shared
reached_on : &[voltaic_ast::Clause] -> Vec<(String, Vec<String>, voltaic_ast::Span)> ! diverge @ clauses shared
collect_calls_block : &Block -> &mut Vec<(String, Vec<String>, voltaic_ast::Span)> -> () ! diverge @ block shared, found shared
collect_calls : &Expr -> &mut Vec<(String, Vec<String>, voltaic_ast::Span)> -> () ! diverge @ e shared, found shared
demands_of : &[voltaic_ast::Clause] -> Vec<Demand> ! mut index + diverge @ clauses owned
demands_with : &[voltaic_ast::Clause] -> bool -> Vec<Demand> ! mut index + diverge @ clauses shared, unit shared
demands_in : &Expr -> Vec<Demand> ! mut index + diverge @ e shared
walk_block : &Block -> &mut Vec<Demand> -> bool -> () ! mut index + diverge @ block shared, found shared, escaping shared
walk_expr : &Expr -> &mut Vec<Demand> -> bool -> () ! mut index + diverge @ e shared, found shared, escaping shared
mutations_of : &[voltaic_ast::Clause] -> Vec<Mutation> ! mut at + diverge @ clauses shared
mutations_in : &Expr -> Vec<Mutation> ! mut at + diverge @ e shared
mutated_block : &Block -> &mut Vec<Mutation> -> () ! mut at + diverge @ block shared, found shared
mutated_condition : &voltaic_ast::Condition -> &mut Vec<Mutation> -> () ! mut at + diverge @ condition shared, found shared
mutated_all : &[Expr] -> &mut Vec<Mutation> -> () ! mut at + diverge @ items shared, found shared
mutated : &Expr -> &mut Vec<Mutation> -> () ! mut at + diverge @ e shared, found shared
note_place : &Expr -> &mut Vec<Mutation> -> () ! diverge @ target shared, found shared
note_call : &Expr -> &str -> &mut Vec<Mutation> -> () @ recv shared, method shared, found shared
note_named : &str -> voltaic_ast::Span -> &mut Vec<Mutation> -> () ! mut at + diverge @ code shared, span owned, found shared
may_need_mut : &[char] -> usize -> usize -> bool ! mut at + diverge @ chars owned, start shared, end owned
member_may_need_mut : &[char] -> usize -> bool ! mut at + diverge @ chars shared, end shared
not_word : char -> bool @ c shared
root_ident : &Expr -> Option<&voltaic_ast::Ident> ! none @ __vlt_a0 shared
returns_unit : &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> &[(String, Ty)] -> bool @ sig shared, clauses shared, globals shared
unit_clause : &voltaic_ast::Clause -> &[(String, Ty)] -> bool ! mut at + mut left + diverge @ clause shared, globals owned
unit_last : &Block -> &[(String, Ty)] -> bool ! mut at + mut left + diverge @ block shared, globals owned
unit_expr : &Expr -> &[(String, Ty)] -> bool ! mut at + mut left + diverge @ e shared, globals owned
ends_in_unit : &Ty -> usize -> bool ! mut at + mut left + diverge @ t shared, arity shared
is_method_ref : &Expr -> bool @ __vlt_a0 shared
root_name : &Expr -> Option<String> ! none @ __vlt_a0 shared
root_path : &Expr -> Option<Vec<String>> ! none @ __vlt_a0 shared
INDEXED : &str
Demand.name field
Demand.mode field
Demand.span field
Touch.0 field
Mutation.name field
Mutation.at field
Mutation.place field
Mutation.touch field
