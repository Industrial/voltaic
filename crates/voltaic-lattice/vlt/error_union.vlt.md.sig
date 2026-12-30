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
hash vh1:bc56a391a902cf545607696fdb31a671a453f688b6f170977c670d1a41a3e38c ErrorUnion::presented
hash vh1:93d14790b1905d03953227091c7d4cc29796e130b4b3c9a356930b1354247555 error_unions
hash vh1:f70636011973a83ca1d6a9fa8cd3ecb9803e35858fc4b7afa1515be02f7a8575 open_error
hash vh1:62753c6682dc07aa5c4eb7a3b4445194fce3ab3563e88c589d370d556dc6a0e3 union_name
hash vh1:3ee4a1b209a0d1b2d6ced8ab9e0031b1c8f67b77afe4d70a048db7b40342118d variant_name
hash vh1:7ae40f788fd220a1a85ac49d128dbe8347519f9be37a2a5fc926afef7225570c unite
hash vh1:85e740cc497f4f5dd6750b61ce21c7376eddb1acab5dfd7ae5c08fba067cf408 bind_unions
