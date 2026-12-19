# voltaic 2 signature sidecar — generated, do not edit
write_type : &Ty -> Option<String> ! none + diverge @ t shared
type_variables : &voltaic_ast::Signature -> Vec<String> ! mut depth + mut name + mut previous @ sig shared
with_owner : &Ty -> &str -> Ty ! diverge @ t shared, owner shared
has_wildcard : &Ty -> bool ! diverge @ __vlt_a0 shared
holed_signature : &voltaic_ast::Signature -> bool @ sig shared
opened : &Ty -> &mut crate::store::Store -> Ty ! diverge @ t shared, store shared
read : &TypeExpr -> Ty ! none + mut built + mut depth + mut index + mut start + diverge @ written shared
read_under : &TypeExpr -> &[(String, Variable)] -> Ty ! none + mut built + mut depth + mut index + mut start + diverge @ written shared, constructors owned
from_text : &str -> Ty ! none + mut built + mut depth + mut index + mut start + diverge @ text shared
from_text_under : &str -> &[(String, Variable)] -> Ty ! none + mut built + mut depth + mut index + mut start + diverge @ text shared, constructors owned
associated : &str -> Option<(&str, &str)> ! none + mut depth + mut index + diverge @ body shared
impl_bound : &str -> Option<(&str, &str)> ! none @ name shared
closure_arguments : &str -> Option<&str> ! none + mut depth @ text shared
balanced : &str -> bool ! mut depth @ text shared
without_lifetime : &str -> &str @ text owned
split_arrow : &str -> Option<usize> ! none + mut depth + mut index + diverge @ text shared
split_arguments : &str -> &[(String, Variable)] -> Vec<Ty> ! none + mut built + mut depth + mut index + mut start + diverge @ body shared, constructors shared
has_top_comma : &str -> bool ! mut depth + mut index + diverge @ text shared
closes : &[u8] -> usize -> bool @ bytes shared, index shared
