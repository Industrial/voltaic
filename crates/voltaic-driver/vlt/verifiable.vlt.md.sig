# voltaic 2 signature sidecar — generated, do not edit
verifiable : &mut Program -> () @ program shared
lower_fn : &mut FnDecl -> () @ f shared
flavour_of : &FnDecl -> Option<Flavour> ! none @ f shared
is_boundary : &Expr -> bool @ __vlt_a0 shared
lower_try : &mut Expr -> Flavour -> () ! mut ? @ e shared, flavour shared
option_match : Expr -> Span -> Expr @ held owned, at owned
result_match : Expr -> Span -> Expr @ held owned, at owned
ident : &str -> Span -> Ident @ text shared, at owned
named : &str -> Span -> Expr @ text owned, at owned
call : Expr -> Expr -> Span -> Expr @ callee owned, argument shared, at owned
returned : Expr -> Span -> Expr @ value owned, at owned
applied : &str -> &str -> Span -> Pattern @ constructor shared, binder shared, at owned
arm : Pattern -> Expr -> Span -> CaseArm @ pattern owned, body owned, at owned
