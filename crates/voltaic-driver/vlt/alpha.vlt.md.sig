# voltaic 2 signature sidecar — generated, do not edit
seeded : BTreeMap<String, String> -> Scope @ imports owned
enter : &mut Scope -> () @ scope shared
leave : &mut Scope -> Option<Vec<(String, String)>> @ scope shared
bind_name : &mut Scope -> &str -> String ! mut scope @ scope unique, name shared
in_frame : &Scope -> &str -> Option<String> ! none @ scope shared, name shared
lookup : &Scope -> &str -> Option<String> ! none @ scope shared, name shared
binds_a_local : &str -> bool @ text shared
bind : &mut Scope -> &mut Ident -> bool -> () ! mut ident + mut scope @ scope shared, ident unique, reuse shared
refer : &mut Scope -> &mut Ident -> () ! mut ident @ scope shared, ident unique
respell_path : &mut Scope -> &str -> String @ scope shared, text shared
respell_type : &mut Scope -> &str -> String ! mut at + mut gap + diverge @ scope shared, text shared
respell_format : &Scope -> &str -> String ! mut at + mut depth + diverge @ scope shared, text shared
bind_pattern : &mut Scope -> &mut Pattern -> bool -> () ! mut ? + mut at + mut field + mut first + mut gap + mut ident + mut scope + mut ty + diverge @ scope shared, p shared, reuse shared
walk_block : &mut Scope -> &mut Block -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, block shared
walk_condition : &mut Scope -> &mut Condition -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, condition shared
walk_guard : &mut Scope -> &mut Guard -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, row shared
walk_type : &mut Scope -> &mut TypeExpr -> () ! mut at + mut gap + mut ty + diverge @ scope shared, ty unique
walk_typed : &mut Scope -> &mut Option<TypeExpr> -> () ! mut at + mut gap + mut ty + diverge @ scope shared, ty shared
undollar : &mut Expr -> () ! mut ? @ e shared
walk_binding : &mut Scope -> &mut Binding -> bool -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, b shared, reuse shared
walk_fn : &mut Scope -> &mut FnDecl -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, f shared
is_receiver : &Pattern -> bool @ __vlt_a0 shared
walk_clause : &mut Scope -> &mut Clause -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, clause shared
walk_where : &mut Scope -> &mut Expr -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, e shared
walk_exprs : &mut Scope -> &mut [Expr] -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, items shared
walk_expr : &mut Scope -> &mut Expr -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, e shared
canonical_call : &mut Expr -> () ! mut ? + diverge @ e shared
method_call : &mut Expr -> () ! mut ? @ e shared
wrapped : &mut Expr -> () ! mut ? + diverge @ arg shared
peeled : &Expr -> &Expr ! diverge @ e owned
atomic : &Expr -> bool @ __vlt_a0 shared
Scope.frames field
Scope.next field
Scope.imports field
Scope.free field
Scope.methods field
Scope.seeded method
