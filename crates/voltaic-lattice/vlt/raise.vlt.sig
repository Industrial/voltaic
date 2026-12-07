# voltaic 2 signature sidecar — generated, do not edit
raise_receivers : &mut [Inferred] -> &Program -> () ! mut changed + mut pair + mut rounds @ definitions shared, program shared
raise_rows : &mut [Inferred] -> &Program -> () ! mut changed + mut definition + mut rounds @ definitions shared, program shared
row_table : &[Inferred] -> Vec<(String, crate::row::Row)> @ definitions shared
join_into : &mut [Inferred] -> &str -> &crate::row::Row -> bool ! mut changed + mut definition @ definitions shared, name shared, reached shared
call_edges : &Program -> Vec<(String, String, String)> @ program shared
methods_of : &Item -> Vec<&voltaic_ast::FnDecl> @ item shared
receiver_mode : &[Inferred] -> &str -> Option<crate::mode::Mode> ! none @ definitions shared, name shared
raise_in : &mut [Inferred] -> &str -> &str -> crate::mode::Mode -> bool ! mut changed + mut pair @ definitions shared, caller shared, binder shared, needed shared
