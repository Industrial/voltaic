# voltaic interface 1.0 — generated, do not edit
edition 4.0
raise_receivers : &mut [Inferred] -> &Program -> &Declarations -> () ! mut at + mut changed + mut pair + mut rounds + diverge @ definitions shared, program shared, known shared
raise_rows : &mut [Inferred] -> &Program -> &crate::driver::Outcome -> &[crate::error_union::ErrorUnion] -> &[(voltaic_ast::Span, String)] -> () ! mut changed + mut definition + mut rank + mut rest + mut rounds + diverge @ definitions shared, program shared, outcome shared, unions shared, receivers shared
effect_parameters : &[Inferred] -> &Program -> &crate::driver::Outcome -> Vec<(String, Vec<(String, crate::row::Row)>)> ! mut rank + mut rest @ definitions shared, program shared, outcome shared
row_of : &str -> &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> crate::row::Row ! mut found + mut rank @ name shared, sig shared, clauses shared
written_parameters : &str -> &voltaic_ast::Signature -> Vec<(String, crate::row::Row)> ! mut rank @ name shared, sig shared
row_scope : &[Inferred] -> &[crate::error_union::ErrorUnion] -> &Program -> &crate::driver::Outcome -> (Vec<(String, crate::row::Row)>, Vec<(String, Vec<(String, crate::row::Row)>)>) ! mut rank + mut rest @ definitions owned, unions shared, program owned, outcome owned
parameters_of : &[(String, Vec<(String, crate::row::Row)>)] -> &str -> Vec<(String, crate::row::Row)> @ parameters shared, name shared
row_table : &[Inferred] -> &[crate::error_union::ErrorUnion] -> &Program -> Vec<(String, crate::row::Row)> @ definitions shared, unions shared, program shared
members_of : &Program -> Vec<voltaic_ast::Span> @ program shared
join_into : &mut [Inferred] -> &str -> &crate::row::Row -> bool ! mut changed + mut definition @ definitions shared, name shared, reached shared
call_edges : &Program -> &Declarations -> Vec<(String, Option<String>, String, Option<String>, String)> ! mut at + diverge @ program shared, known shared
owner_in : &Item -> Option<String> ! none @ __vlt_a0 shared
receiver_type : &voltaic_ast::FnDecl -> Option<&str> -> &[String] -> &Declarations -> Option<String> ! none + mut at + diverge @ f shared, owner shared, path shared, known shared
written_parameter : &voltaic_ast::FnDecl -> &str -> Option<&str> -> Option<Ty> ! none @ f shared, root shared, owner shared
referent : &Ty -> Ty ! diverge @ t shared
methods_of : &Item -> Vec<&voltaic_ast::FnDecl> @ item shared
receiver_mode : &[Inferred] -> &str -> Option<&str> -> Option<crate::mode::Mode> ! none @ definitions shared, name shared, target shared
raise_in : &mut [Inferred] -> &str -> Option<&str> -> &str -> crate::mode::Mode -> bool ! mut changed + mut pair @ definitions shared, caller shared, owner shared, binder shared, needed shared
hash vh1:6f1cc33256ddbe9abd285eb7d7450d5244c895a35c05da4ca16963a092e39719 raise_receivers
hash vh1:6a291666dd0f0cec7a71dfdcc49c7f6dfa809c8f74b35cce5b77c860940da6fd raise_rows
hash vh1:bf78c103c59ccc80720b8d0c247f3af226e978acffe3974106724201047aeee3 effect_parameters
hash vh1:e9b060260fb965b4a5e8b8d89a9f25ab6dad296d0b9702cb24350aa9477efded row_of
hash vh1:f73a2a9b9c4d167d63abc0c1df5b9c8d0c806ad6f331f84fed4acbb7b1d9dd3d written_parameters
hash vh1:36a2deb4ec122f72e53984c2e76c7d64a81341036134a5657a2bd68f5e4f6c60 RowTable
hash vh1:e8daef73ea5b097526d97a920d0a1613ead7282af25c8f065ac64ec4c550e505 row_scope
hash vh1:2fcf2d7112090b5173b78f04f1bfcb4e98db6a45c135f877b0f6c2b61971c99b parameters_of
hash vh1:a5e40715af5fd206c112d42e783e97744149ce5d870e46f0c1c803f22b6b1499 owner_in
hash vh1:09af01d45266ebbc456c59ec26900fab016aea75ed328227182877e91ca9e3e9 receiver_type
hash vh1:e5006cd5ac60c6a9b43f3ae937006a525859dc3bc2453831961e084937446570 methods_of
hash vh1:4bf6223aa0d5173dd2bba39f516994b0d869568af3461f2e8ae217af76f651c8 receiver_mode
