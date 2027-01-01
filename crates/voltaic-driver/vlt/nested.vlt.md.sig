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
hash vh1:b0ca18630719352706b3aea659517766e412aa5173f5fcee50260133b7d7b076 WRAP
hash vh1:a2913c6ac3a45f73e5a2941db6b84c726d952c9ccd42f3e77f9fe30b3000d43a RUNNING
hash vh1:27e1e11bd58f8a0984af730978cdcc4fba56ca33306805f23d6e7acf822ac198 Nested
hash vh1:96116b5dcbde58de4aadd8ef22c2c43ab81f24f2ad2118e6cbb55392053b3a55 slotted
hash vh1:a1a9f10434e33eeb2804d0856320505457b0c158758283fb972dbd57c0680778 callee_of
hash vh1:a6c7af04769e029da11908fa2804eec01f9a4616c92542f7e283fbe85498fa16 inner_of
hash vh1:f88d7b274f966c4ced625557b7c7d0c41b88176f219cd63d02e941c8e00288d0 nested_row
hash vh1:d9339e1fcdead2019e78aa07c5a58cc8c6799edd020f12194bf8527cf86fca9c resumables
