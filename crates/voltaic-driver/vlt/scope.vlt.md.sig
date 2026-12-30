# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
drop : ShadowReading -> () @ it unique
enter : ShadowReading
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
scope_binding : &Binding -> &mut Scopes -> Option<Expr> ! none + mut best + mut depth + mut i + mut j + mut previous + mut row + diverge @ b owned, walk shared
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
Shadow.binds field
Shadow.over field
Scopes.frames field
Scopes.found field
Scopes.reading field
Scopes.fields field
Scopes.mixed field
Scopes.assigns field
ShadowReading.previous field
ShadowReading.drop method
ShadowReading.enter method
Reading.Shadows variant 0
Reading.Flip variant 0
Reading.Typos variant 0
instance Drop ShadowReading
hash vh1:fd67c896eedbffec000e2d85d0f9ac9df1bcb429bbee5aaeca93990a1ee869c7 bound_in
hash vh1:7da5dc8053a56cdcaf54d87d1b077844b2915b07c30aeff23ea98745eeb260c3 bound_in_fn
hash vh1:0dfd2245e367e7decb2b4912f35e63146f0384b8d794f168d1056c3f9aa71ec2 bound_site
hash vh1:17a101423a268489373e61a430d73ab7dca81f5f3e83a06fb32317c727490480 field_shadows
hash vh1:54a596bda32415a94d52967560c903002d7009146ef52c3648a766f62fa28ffd receives
hash vh1:8c8182958ad40a1cee27f4be5d069eddeffd183d4a22fbed419c647f1acda79a record_fields
hash vh1:61f02fcc75b0afd1d4c8754d7b7a1e40b3b1dd742b849a178015821f765e53cc field_reads
hash vh1:a11e067a3779ac3dc2116e19daf2f60c8bf65e6c24de27ef3d21d0ba6cba36f9 member_names
hash vh1:18aae97fb237264f0d3a0d4418d94b47bac18060844282ce23573fe1d0e50a64 binder_site
hash vh1:aa7baec026a75208d016ed0c75485601c22e894a564fefef6def7e7c829d8814 Reading
hash vh1:f98bf333077ec6c5b587649e4025164d529482c3ec4c7d8f41b69cdf4b00328c Shadow
hash vh1:73d1e2dd3dd67aa2aa65e59c39c4bb58ff43e1a1e29eaeaee3daeda739ab6434 Scopes
hash vh1:1f334808128ef767ec36fe4e3c7d942ce2a70c038f8e5f092c27f4234c34880b scopes_of
hash vh1:c6bb8e1fa53cf14dd477311ffd0faedce5904e5a9d4b82c7f160b0a92e6a389b reassign
hash vh1:7d5fda0dc586a7ac14bcb8e3ff9de0ba2a56aac145a21bda2ed5e381a9b15b91 ShadowReading
hash vh1:5bb99d30072065986a3d7fe48ceff6491b99e1b40f8bc9d5eb9ca9b3a5bca82d ShadowReading::enter
hash vh1:ef4d39334456dcd9b4c6a512c9b1e2031231b338c64eca35de8619ae01fe8537 typo_bindings
hash vh1:751328ecafd6a75840431d1deddb625a361f4bc27f671dc2dfdef760cf3a4004 edits
