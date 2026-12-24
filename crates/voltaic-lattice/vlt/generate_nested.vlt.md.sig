# voltaic 2 signature sidecar — generated, do not edit
tried_type : &Expr -> Span -> &mut Store -> &Scope -> Ty @ inner shared, span shared, store shared, env shared
record_type : &Expr -> &[voltaic_ast::FieldInit] -> Option<&Expr> -> Span -> &mut Store -> &Scope -> Option<Ty> ! none @ head shared, fields shared, base shared, span shared, store shared, env shared
field_type : &voltaic_ast::FieldInit -> &mut Store -> &Scope -> Ty @ field shared, store owned, env owned
constructor_path : &Expr -> Option<&str> ! none @ head shared
tuple_type : &[Expr] -> &mut Store -> &Scope -> Ty @ items shared, store shared, env shared
holds_do : &Expr -> bool @ __vlt_a0 shared
do_type : &Block -> Span -> &mut Store -> &Scope -> Ty @ body shared, span shared, store shared, env shared
deep_block : &Block -> &mut Store -> &Scope -> Ty ! mut last @ block owned, store shared, env shared
statement_type : &Expr -> &mut Store -> &mut Scope -> Ty @ e owned, store owned, env owned
bind_statement : &voltaic_ast::Binding -> &mut Store -> &mut Scope -> Ty @ b shared, store shared, env shared
condition_scope : &voltaic_ast::Condition -> &mut Store -> &mut Scope -> () @ condition shared, store shared, env shared
widened : &Expr -> bool @ __vlt_a0 shared
deeper : &Expr -> &mut Store -> &Scope -> Ty ! mut arrow + mut field @ e owned, store owned, env owned
over_function : &Expr -> Ty -> &mut Store -> &Scope -> () @ function shared, field shared, store shared, env shared
method_result : &Expr -> &[Expr] -> Vec<Ty> -> voltaic_ast::Span -> &mut Store -> &Scope -> Ty @ callee shared, args shared, typed owned, span owned, store owned, env owned
called_method : &str -> &Expr -> Vec<Ty> -> voltaic_ast::Span -> &mut Store -> &Scope -> Ty @ name shared, recv shared, args owned, span shared, store shared, env shared
arguments : &[Expr] -> bool -> &mut Store -> &Scope -> Vec<Ty> ! mut arrow @ items shared, trailing shared, store shared, env shared
argument_type : &Expr -> &mut Store -> &Scope -> Ty ! mut arrow @ e owned, store owned, env owned
typed_lambda : &Expr -> &mut Store -> &Scope -> (Ty, Ty) ! mut arrow @ e shared, store shared, env shared
without_unit : Vec<Ty> -> Vec<Ty> @ found owned
is_method_ref : &Expr -> bool @ __vlt_a0 shared
each : &[Expr] -> &mut Store -> &Scope -> Ty @ items shared, store shared, env shared
str_ref : Ty
