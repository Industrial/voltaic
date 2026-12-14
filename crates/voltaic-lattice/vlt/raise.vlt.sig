# voltaic 2 signature sidecar — generated, do not edit
raise_receivers : &mut [Inferred] -> &Program -> () ! mut changed + mut pair + mut rounds + diverge @ definitions shared, program shared
raise_rows : &mut [Inferred] -> &Program -> &crate::driver::Outcome -> &[crate::error_union::ErrorUnion] -> () ! mut changed + mut definition + mut rank + mut rest + mut rounds + diverge @ definitions shared, program shared, outcome shared, unions shared
effect_parameters : &[Inferred] -> &Program -> &crate::driver::Outcome -> Vec<(String, Vec<(String, crate::row::Row)>)> ! mut rank + mut rest @ definitions shared, program shared, outcome shared
row_of : &str -> &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> crate::row::Row ! mut found + mut rank @ name shared, sig shared, clauses shared
written_parameters : &str -> &voltaic_ast::Signature -> Vec<(String, crate::row::Row)> ! mut rank @ name shared, sig shared
row_scope : &[Inferred] -> &[crate::error_union::ErrorUnion] -> &Program -> &crate::driver::Outcome -> (Vec<(String, crate::row::Row)>, Vec<(String, Vec<(String, crate::row::Row)>)>) ! mut rank + mut rest @ definitions owned, unions shared, program owned, outcome owned
parameters_of : &[(String, Vec<(String, crate::row::Row)>)] -> &str -> Vec<(String, crate::row::Row)> @ parameters shared, name shared
row_table : &[Inferred] -> &[crate::error_union::ErrorUnion] -> Vec<(String, crate::row::Row)> @ definitions shared, unions shared
join_into : &mut [Inferred] -> &str -> &crate::row::Row -> bool ! mut changed + mut definition @ definitions shared, name shared, reached shared
call_edges : &Program -> Vec<(String, String, String)> @ program shared
methods_of : &Item -> Vec<&voltaic_ast::FnDecl> @ item shared
receiver_mode : &[Inferred] -> &str -> Option<crate::mode::Mode> ! none @ definitions shared, name shared
raise_in : &mut [Inferred] -> &str -> &str -> crate::mode::Mode -> bool ! mut changed + mut pair @ definitions shared, caller shared, binder shared, needed shared
