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
