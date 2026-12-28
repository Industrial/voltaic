# voltaic 2 signature sidecar — generated, do not edit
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
