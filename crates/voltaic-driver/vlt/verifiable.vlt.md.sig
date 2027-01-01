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
hash vh1:69e6ca4a5cb483be1c3a6ff2390d04890c22921d582c5165e4ad19d385b734e4 verifiable
hash vh1:ff29de928f71722a7333ab6468723ec01edb56cacc02583f40f55dd6b842e3ea flavour_of
hash vh1:6774d6e9af03e64e9c7ff77119e19a9e2a0f26270e576ce59fbaf7983b9a4bb4 is_boundary
hash vh1:d5d685d810944f0dbae021386e53b2c7829f5c83ec91efdf4659beb2ee0e0e80 lower_try
