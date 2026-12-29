# voltaic interface 1.0 — generated, do not edit
edition 4.0
slotted : &str -> &str -> &Expr -> Option<Expr> ! none @ slot shared, name shared, value shared
callee_of : &Expr -> Option<String> ! none @ __vlt_a0 shared
inner_of : &Stmt -> Option<Expr> ! none @ stmt shared
nested_row : Expr -> &[Nested] -> Expr ! mut b @ e shared, known shared
resumables : &Program -> &[&Oracle] -> Vec<Nested> @ program shared, found shared
WRAP : &str
RUNNING : &str
Nested.name field
Nested.owner field
Nested.element field
hash vh1:6c0ab3d35f2f99860379421ccf07016af3d26c618106a5e6d903d7df0fd06e0e WRAP
hash vh1:bea059448d9362e58576dac9e0433d38a3e681defe32fd37bcd70547c62cb1b1 RUNNING
hash vh1:27e1e11bd58f8a0984af730978cdcc4fba56ca33306805f23d6e7acf822ac198 Nested
hash vh1:96116b5dcbde58de4aadd8ef22c2c43ab81f24f2ad2118e6cbb55392053b3a55 slotted
hash vh1:a1a9f10434e33eeb2804d0856320505457b0c158758283fb972dbd57c0680778 callee_of
hash vh1:c58ad285c92c737a62a620bd182d3852c4c9b29ec9c471dad54207bdc327aeef inner_of
hash vh1:360b571c2e195338cd2ab5d24ef7361da02ed4fbafb457962df5849e47ef9b22 nested_row
hash vh1:c0a130649f0acabac1456c5128767c694fefaa8180365f0edd2ce3f8a102b117 resumables
