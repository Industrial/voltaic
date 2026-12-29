# voltaic interface 1.0 — generated, do not edit
edition 4.0
arrows : &mut Program -> Vec<Unresolved> ! mut i + diverge @ program shared
refusal : Span -> String -> bool -> Unresolved ! mut i + diverge @ span owned, text shared, curried shared
nested_arrow : &str -> bool ! mut i + diverge @ text shared
note : &RefCell<Vec<(Span, String, bool)>> -> &TypeExpr -> () ! mut i + diverge @ found shared, ty shared
fn_arrows : &FnDecl -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ f shared, found shared
item_arrows : &Item -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ item shared, found shared
arrow_site : &mut Expr -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ e shared, found shared
hash vh1:516a1d2f68d42a7040aa5db6b37503896415822f20349b6c1f908c5fbba5cb76 arrows
hash vh1:1770661ea13deab027987d1e744bd97bae9f9270d96978c160adf8c21ab4f2aa arrow_site
