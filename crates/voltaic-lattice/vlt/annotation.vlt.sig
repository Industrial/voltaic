# voltaic 2 signature sidecar — generated, do not edit
write_type : &Ty -> Option<String> ! none @ t shared
type_variables : &voltaic_ast::Signature -> Vec<String> @ sig shared
with_owner : &Ty -> &str -> Ty @ t shared, owner shared
read : &TypeExpr -> Ty @ written shared
read_under : &TypeExpr -> &[(String, Variable)] -> Ty @ written shared, constructors owned
from_text : &str -> Ty @ text shared
from_text_under : &str -> &[(String, Variable)] -> Ty @ text shared, constructors owned
associated : &str -> Option<(&str, &str)> ! none @ body shared
impl_bound : &str -> Option<(&str, &str)> ! none @ name shared
closure_arguments : &str -> Option<&str> ! none @ text shared
balanced : &str -> bool @ text shared
without_lifetime : &str -> &str @ text owned
split_arrow : &str -> Option<usize> ! none @ text shared
split_arguments : &str -> &[(String, Variable)] -> Vec<Ty> @ body shared, constructors shared
has_top_comma : &str -> bool @ text shared
closes : &[u8] -> usize -> bool @ bytes shared, index shared
