# voltaic interface 1.0 — generated, do not edit
edition 4.0
arrows : &mut Program -> Vec<Unresolved> ! mut i + diverge @ program shared
refusal : Span -> String -> bool -> Unresolved ! mut i + diverge @ span owned, text shared, curried shared
nested_arrow : &str -> bool ! mut i + diverge @ text shared
note : &RefCell<Vec<(Span, String, bool)>> -> &TypeExpr -> () ! mut i + diverge @ found shared, ty shared
fn_arrows : &FnDecl -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ f shared, found shared
item_arrows : &Item -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ item shared, found shared
arrow_site : &mut Expr -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ e shared, found shared
hash vh1:5cb4eebff05ddd19dd9ed35fd3b8b3cfd93d9812858183f8f1e9cb26660f42ab arrows
hash vh1:e4586d74796494ee5aa6ebfbf934f00ed8cab761ded45b940616b28fc9e831ee arrow_site
