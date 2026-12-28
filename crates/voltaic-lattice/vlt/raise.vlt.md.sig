# voltaic 2 signature sidecar — generated, do not edit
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
