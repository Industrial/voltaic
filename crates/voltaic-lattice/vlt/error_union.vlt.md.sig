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
hash vh1:eab29831b1f1cd3efdb8d876bb204703784aecd35a02a6abeaf493e4e8a6d92f error_unions
hash vh1:87aacfd56f72ec95efd6d2118f9c18a1329c2e43f6929583049df5b9d9c9e072 open_error
hash vh1:62753c6682dc07aa5c4eb7a3b4445194fce3ab3563e88c589d370d556dc6a0e3 union_name
hash vh1:bc16453f1206603815b0095ad47ea8ed6669ec506f2e3170c9cc6904e216d7ff variant_name
hash vh1:ad5dfda94d86426ff6e2ef9731007d0473fd683ba67e13a6ee2c48aadc0eb66b unite
hash vh1:85084d9b84b45fcdd1699b450b250aab5986c650b7193a8862b9e1a905ba0e71 bind_unions
