# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
Flavour.Optional variant 0
Flavour.Fallible variant 0
hash vh1:4eee465c35c78fc06ff847143c04bdb6d8dd8e5a051a4eda5cae70804dee7490 Flavour
hash vh1:333dfcd8caa4be4f90537deae80059a9e7dbaa87e39d1b9d1b6b969cd9f04ec6 verifiable
hash vh1:b39b46fbce1089e44a5e10f7909d68d59e22b119c10da9c1fec9fa9348cb1604 flavour_of
hash vh1:6774d6e9af03e64e9c7ff77119e19a9e2a0f26270e576ce59fbaf7983b9a4bb4 is_boundary
hash vh1:62bb18fba2e2b55fafa4c4406d986bd85d6dce7a3d97b0e245689fdfa1753233 lower_try
