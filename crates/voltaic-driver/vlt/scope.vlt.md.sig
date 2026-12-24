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
