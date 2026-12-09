# voltaic 2 signature sidecar — generated, do not edit
arrows : &mut Program -> Vec<Unresolved> @ program shared
refusal : Span -> String -> bool -> Unresolved @ span owned, text shared, curried shared
note : &RefCell<Vec<(Span, String, bool)>> -> &TypeExpr -> () @ found shared, ty shared
fn_arrows : &FnDecl -> &RefCell<Vec<(Span, String, bool)>> -> () @ f shared, found shared
item_arrows : &Item -> &RefCell<Vec<(Span, String, bool)>> -> () @ item shared, found owned
arrow_site : &mut Expr -> &RefCell<Vec<(Span, String, bool)>> -> () @ e shared, found owned
