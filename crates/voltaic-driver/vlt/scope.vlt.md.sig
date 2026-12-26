# voltaic 2 signature sidecar — generated, do not edit
bound_in : &mut Item -> Vec<(String, Span)> ! mut end @ item shared
bound_in_fn : &mut FnDecl -> Vec<(String, Span)> ! mut end @ f shared
bound_fn : &mut FnDecl -> &RefCell<Vec<(String, Span)>> -> () ! mut end @ f shared, names shared
clause_scopes : &FnDecl -> &RefCell<Vec<(String, Span)>> -> () ! mut end @ f shared, names shared
scoped : Vec<String> -> Span -> &RefCell<Vec<(String, Span)>> -> () @ found shared, within owned, names shared
introduced : &Expr -> Vec<String> @ __vlt_a0 shared
block_scopes : &Block -> &RefCell<Vec<(String, Span)>> -> () @ body shared, names shared
extent : &Block -> Span @ body shared
row_scopes : &Guard -> &RefCell<Vec<(String, Span)>> -> () @ row shared, names shared
condition_scopes : &Condition -> Span -> &RefCell<Vec<(String, Span)>> -> () @ condition shared, body shared, names shared
owned_blocks : &Expr -> Vec<&Block> @ e shared
bound_site : &Expr -> &RefCell<Vec<(String, Span)>> -> () ! mut end @ e shared, names shared
field_shadows : &mut Program -> Vec<Unresolved> ! mut owner + diverge @ program shared
shadows_among : &mut [Item] -> Vec<Unresolved> ! mut owner + diverge @ items shared
receives : &FnDecl -> bool @ f shared
is_receiver : &Pattern -> bool @ __vlt_a0 shared
record_fields : &DataDecl -> Vec<Ident> @ d shared
member_shadows : &mut FnDecl -> &str -> &[Ident] -> Vec<Unresolved> ! diverge @ f shared, owner shared, fields shared
field_shadow : &str -> &Ident -> &(String, Span, &'static str) -> Unresolved @ owner shared, field shared, site shared
receiver_shadow : &(String, Span, &'static str) -> Unresolved @ site shared
field_reads : &mut Program -> Vec<Span> ! diverge @ program shared
member_names : &mut FnDecl -> Vec<(String, Span, &'static str)> ! diverge @ f shared
is_bare_read : &Expr -> &Ident -> bool @ __vlt_a0 shared, name shared
clause_sites : &FnDecl -> &RefCell<Vec<(String, Span, &'static str)>> -> () ! diverge @ f shared, sites shared
pattern_sites : &Pattern -> &str -> &RefCell<Vec<(String, Span, &'static str)>> -> () ! diverge @ p shared, kind owned, sites shared
own_binder : &Pattern -> Option<&Ident> ! none @ __vlt_a0 shared
sub_patterns : &Pattern -> Vec<&Pattern> @ __vlt_a0 shared
condition_sites : &Condition -> &RefCell<Vec<(String, Span, &'static str)>> -> () ! diverge @ condition shared, sites shared
binder_site : &Expr -> &RefCell<Vec<(String, Span, &'static str)>> -> () ! diverge @ e shared, sites shared
scopes_of : &mut Program -> Reading -> Scopes ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut owner + mut previous + mut row + mut stmt + mut walk + diverge @ program shared, reading owned
reassign : &mut Program -> Vec<Unresolved> ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut owner + mut previous + mut row + mut stmt + mut walk + diverge @ program shared
enter : ShadowReading
drop : ShadowReading -> () @ it unique
typo_bindings : &Program -> Vec<(Span, String, String, Span)> ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut owner + mut previous + mut row + mut stmt + mut walk + diverge @ program shared
scope_items : &mut [Item] -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut owner + mut previous + mut row + mut stmt + mut walk + diverge @ items shared, walk unique
scope_fn : &mut FnDecl -> Vec<String> -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ f shared, fields shared, walk unique
scope_block : &mut Block -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ body shared, walk shared
scope_body : &mut Expr -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ body shared, walk shared
bind : &mut Scopes -> &str -> Option<usize> -> Span -> () @ walk shared, name shared, id owned, at owned
bind_pattern : &Pattern -> &mut Scopes -> () ! diverge @ p shared, walk shared
lookup : &Scopes -> &str -> Option<(usize, Option<usize>, Span)> ! none + mut depth + diverge @ walk shared, name shared
is_outer : &Scopes -> &str -> usize -> bool ! mut depth + diverge @ walk shared, name shared, top shared
scope_stmts : &mut [Stmt] -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ stmts shared, walk shared
scope_binding : &Binding -> &mut Scopes -> Option<Expr> ! none + mut best + mut depth + mut i + mut j + mut previous + mut row + diverge @ b owned, walk owned
assignable : &Binding -> Option<Vec<Ident>> ! none @ b shared
assignment : &Binding -> Expr @ b shared
tuple_target : &Pattern -> Expr @ p shared
field_assignment : &Binding -> &Ident -> Expr @ b shared, name shared
mixed_pattern : &Binding -> &Scopes -> Unresolved @ b shared, walk shared
neighbour : &Scopes -> &str -> usize -> Option<(String, Span)> ! none + mut best + mut depth + mut i + mut j + mut previous + mut row + diverge @ walk shared, name shared, top shared
edits : &str -> &str -> usize ! mut i + mut j + mut previous + mut row + diverge @ a shared, b shared
field_read : &Scopes -> &Expr -> Option<Expr> ! none + mut depth + diverge @ walk shared, e shared
collapsed : &Expr -> Option<Expr> ! none @ body shared
scope_use : &mut Scopes -> &Ident -> bool -> () ! mut depth + diverge @ walk shared, name shared, shorthand shared
scope_condition : &mut Condition -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ condition shared, walk shared
scope_exprs : &mut [Expr] -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ exprs shared, walk shared
scope_expr : &mut Expr -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ e shared, walk unique
scope_children : &mut Expr -> &mut Scopes -> () ! mut ? + mut arm + mut best + mut depth + mut i + mut j + mut previous + mut row + mut stmt + mut walk + diverge @ e shared, walk shared
placement : &Scopes -> &Expr -> (Span, &'static str) ! mut depth + diverge @ walk shared, target shared
Shadow.name field
Shadow.binder field
Shadow.uses field
Shadow.shorthand field
Shadow.nested field
Shadow.near field
Scopes.frames field
Scopes.found field
Scopes.reading field
Scopes.fields field
Scopes.mixed field
Scopes.assigns field
ShadowReading.previous field
ShadowReading.enter method
ShadowReading.drop method
