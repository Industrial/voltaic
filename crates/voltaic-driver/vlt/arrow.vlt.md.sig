# voltaic 2 signature sidecar — generated, do not edit
arrows : &mut Program -> Vec<Unresolved> ! mut i + diverge @ program shared
refusal : Span -> String -> bool -> Unresolved ! mut i + diverge @ span owned, text shared, curried shared
nested_arrow : &str -> bool ! mut i + diverge @ text shared
note : &RefCell<Vec<(Span, String, bool)>> -> &TypeExpr -> () ! mut i + diverge @ found shared, ty shared
fn_arrows : &FnDecl -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ f shared, found shared
item_arrows : &Item -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ item shared, found shared
arrow_site : &mut Expr -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ e shared, found shared
