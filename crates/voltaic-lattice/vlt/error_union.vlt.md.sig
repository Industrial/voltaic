# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_generated : ErrorUnion -> bool @ it shared
presented : ErrorUnion -> &Row -> Row ! mut found @ it shared, row shared
error_unions : &[crate::generate::Inferred] -> &Program -> &crate::driver::Outcome -> Vec<ErrorUnion> ! mut ret + diverge @ definitions shared, program shared, outcome shared
open_error : &Ty -> Option<Ty> ! none + mut ret + diverge @ whole shared
union_name : &str -> String @ function shared
variant_name : &Ty -> Option<String> ! none @ held shared
variants_of : &[Ty] -> &str -> &Program -> Option<Vec<(String, Ty)>> ! none @ fails shared, name shared, program shared
unsigned : &Item -> &str -> bool @ __vlt_a0 shared, name shared
declares : &Program -> &str -> bool @ program shared, name shared
declared_name : &Item -> Option<&str> ! none @ __vlt_a0 shared
unite : &mut [crate::generate::Inferred] -> &Program -> &crate::driver::Outcome -> &[(voltaic_ast::Span, String)] -> Vec<ErrorUnion> ! mut pair + mut ret + mut rounds + mut unions + diverge @ definitions shared, program shared, solved shared, receivers shared
bind_unions : &mut crate::store::Store -> &[crate::generate::Inferred] -> &[ErrorUnion] -> &crate::driver::Outcome -> () ! mut ret + diverge @ store shared, definitions shared, unions shared, solved shared
ErrorUnion.function field
ErrorUnion.name field
ErrorUnion.error field
ErrorUnion.members field
ErrorUnion.span field
ErrorUnion.is_generated method
ErrorUnion.presented method
hash vh1:38c2eb14b828ba3bdeb49b5e55e3a36f79b5ad38688f61ceee9a47f3570c39c2 ErrorUnion
hash vh1:ce5d6f83e464251c9fec31c222875dbaff9e0683c21b93738cbaca094568afa3 ErrorUnion::is_generated
hash vh1:42c2ba08c3667531e3575d097c7f4bce2e417eae60b77d4ff39a2286da045248 ErrorUnion::presented
hash vh1:9c9c749615213291c0ffdb1a075c3b55048cd17e1c883cecbb9734a21d2bc419 error_unions
hash vh1:87aacfd56f72ec95efd6d2118f9c18a1329c2e43f6929583049df5b9d9c9e072 open_error
hash vh1:62753c6682dc07aa5c4eb7a3b4445194fce3ab3563e88c589d370d556dc6a0e3 union_name
hash vh1:bc16453f1206603815b0095ad47ea8ed6669ec506f2e3170c9cc6904e216d7ff variant_name
hash vh1:7e99cf126cb03582b865187096a9e4c72e6aa0e7537668f14bc202cbaca8e439 unite
hash vh1:ba5cdaeae1a81426a2611b229fc8de2488130dfda7a5975bfcfbb408ab936143 bind_unions
