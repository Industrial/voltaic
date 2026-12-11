# voltaic 2 signature sidecar — generated, do not edit
arrows : &mut Program -> Vec<Unresolved> ! mut i @ program shared
refusal : Span -> String -> bool -> Unresolved ! mut i @ span owned, text shared, curried shared
nested_arrow : &str -> bool ! mut i @ text shared
note : &RefCell<Vec<(Span, String, bool)>> -> &TypeExpr -> () ! mut i @ found shared, ty shared
fn_arrows : &FnDecl -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i @ f shared, found shared
item_arrows : &Item -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i @ item shared, found owned
arrow_site : &mut Expr -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i @ e shared, found owned
