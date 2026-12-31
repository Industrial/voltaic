# voltaic interface 1.0 — generated, do not edit
edition 4.0
arrows : &mut Program -> Vec<Unresolved> ! mut i + diverge @ program shared
refusal : Span -> String -> bool -> Unresolved ! mut i + diverge @ span owned, text shared, curried shared
nested_arrow : &str -> bool ! mut i + diverge @ text shared
note : &RefCell<Vec<(Span, String, bool)>> -> &TypeExpr -> () ! mut i + diverge @ found shared, ty shared
fn_arrows : &FnDecl -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ f shared, found shared
item_arrows : &Item -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ item shared, found shared
arrow_site : &mut Expr -> &RefCell<Vec<(Span, String, bool)>> -> () ! mut i + diverge @ e shared, found shared
hash vh1:88ca135fe8343949215fe738403af3c52f5750863c26aa05d0681f46f0cc2de9 arrows
hash vh1:e4586d74796494ee5aa6ebfbf934f00ed8cab761ded45b940616b28fc9e831ee arrow_site
