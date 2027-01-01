# voltaic interface 1.0 — generated, do not edit
edition 4.0
row : Expr -> &Stmt -> Stmt @ expr owned, was shared
unpure : &Stmt -> Stmt ! mut b @ stmt shared
unpure_expr : &Expr -> Expr @ e shared
mentioned : &[Stmt] -> Vec<String> @ stmts shared
rust_type : &str -> String @ text shared
element_of : &str -> Option<String> ! none @ text shared
head_of : &str -> Option<(String, Vec<String>)> ! none @ text shared
carriers : &[Oracle] -> Vec<&Oracle> @ oracles shared
resumable_fn : &FnDecl -> &[&'a Oracle] -> Option<&Oracle> ! none @ f shared, found shared
prepare : &mut Program -> Prepared ! mut spans + mut stmt + diverge @ program shared
checkpoint_of : &Expr -> Option<(Expr, Span)> ! none @ e shared
drawn : &mut [Stmt] -> &mut Prepared -> &[Nested] -> &[crate::suspend::Operation] -> () ! mut stmt + diverge @ stmts shared, spans shared, known shared, operations shared
lower : &mut Program -> &Store -> &Outcome -> &[Oracle] -> &Prepared -> Vec<Unresolved> ! mut at + mut f + mut last + mut offset @ program shared, store shared, outcome shared, oracles shared, prepared shared
machine_of : &mut FnDecl -> &Oracle -> &Machine -> Option<Vec<Item>> ! none + mut f @ f unique, oracle shared, machine shared
is_borrow : &str -> bool @ text shared
shape_of : &[DefinitionHash] -> &FnDecl -> u64 @ hashes shared, f shared
data_of : &str -> &[State] -> &str -> &[String] -> Span -> DataDecl @ owner shared, states shared, element shared, derives shared, at owned
rebound : &State -> Block @ state shared
is_do : &Stmt -> bool @ stmt shared
silenced : &mut FnDecl -> () ! mut last @ f shared
held_in : &[Span] -> &Expr -> bool ! diverge @ marks shared, __vlt_a1 shared
unsolved_collection : &str -> String @ name shared
hash vh1:1ff7ced4376785d3d50d018f5b6fa1734fee76dbf299b70afd135c082a6691ff row
hash vh1:8a811bf192c18a94724a2f6266dac2a9d63f94ea46847a67b95a0ffefd4850f1 unpure
hash vh1:3d2cff36acbfef51ee5c751b65883d4d71659ac6f4e94a18bf06c1e2dca1c45c unpure_expr
hash vh1:101d253f6cf0ba22063fdc6660712de055ce8ab9872ec40b7f5e712cc8ccd03e mentioned
hash vh1:a444f4ad2f0560b0bb64d9a489a9c0f0bacf898c09a5a44048c755ca58d16ff0 rust_type
hash vh1:77991e9e8f6c5c8e0af0288ad6edb532486c323b5174a99a825cd0a72a108cf9 element_of
hash vh1:d4dc7a3f6fbfcfca9f8e4a7ac06a04bd7916edf88ab0fecebc7d64a07e503811 head_of
hash vh1:79ceafa4abe333f0f0474b8e04b0448e4106c80dd45f789e5ee27a564044a755 resumable_fn
hash vh1:49a61af614b2ccc892cc6ddf428b440f38925c14c745df6cc9eda7392eb3b9ad prepare
hash vh1:65dc56edb916bf782ce9d53f86fe403294ba527c19d54a51ed9a1c64c68d55be lower
hash vh1:273203e66180e2736cda34b8cdfac3aa5c1c84ed0f2839e6c194ed916f56572c rebound
hash vh1:d265717c29c5c24c3ec44c7c1973c51a364642143bd61c4efb4e0ad34fe5b817 held_in
hash vh1:3988979635d1f4a23f81fbec7d1c171e08d6856fb5555d34373893909270cc25 unsolved_collection
