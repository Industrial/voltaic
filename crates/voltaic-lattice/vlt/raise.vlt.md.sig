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
hash vh1:7a3dfaf94ef433c5024207310567451f95cace5ff4ea5e85ec4aea5ffa8d2d60 raise_receivers
hash vh1:c2f7689e74a88700bbb7212ff49b1818db8f6a5a0f0a1589f60c0b66d370b7b2 raise_rows
hash vh1:73817b2b4f4ca9fbf44415b9fe8a3c3fdc8e35a18904a587310a43d4dd0c051d effect_parameters
hash vh1:cd509039790d66f6588854ea9fed7dbd5299388fdfa1f690208bf480ebe51ea1 row_of
hash vh1:896ab2f863b318a9a8aecf6cd149f0bbf7026e7cf5c18d28f109e18aef1f69b8 written_parameters
hash vh1:36a2deb4ec122f72e53984c2e76c7d64a81341036134a5657a2bd68f5e4f6c60 RowTable
hash vh1:d33c001a3bdbb3b58343957a3eb85f7ad09ae1c3a13bfc661eb2fcb977dc5642 row_scope
hash vh1:7bcfaf1dec74a487fff3101dee3bc5cbcdab2328e16b4f0f4a719b4d06b94b43 parameters_of
hash vh1:a5e40715af5fd206c112d42e783e97744149ce5d870e46f0c1c803f22b6b1499 owner_in
hash vh1:150139c4741e2f8ae7184ad13985fe767290be68c3bc363c89fe081ea3bc81ac receiver_type
hash vh1:e5006cd5ac60c6a9b43f3ae937006a525859dc3bc2453831961e084937446570 methods_of
hash vh1:42c139be561e4d4a706bd1ed0a040a092b3957e46d119c157fb99a78189d41ec receiver_mode
