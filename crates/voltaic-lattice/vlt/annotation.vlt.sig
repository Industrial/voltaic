# voltaic 2 signature sidecar — generated, do not edit
write_type : &Ty -> Option<String> ! none @ t shared
with_owner : &Ty -> &str -> Ty @ t owned, owner shared
read : &TypeExpr -> Ty @ written shared
read_under : &TypeExpr -> &[(String, Variable)] -> Ty @ written shared, constructors owned
from_text : &str -> Ty @ text shared
from_text_under : &str -> &[(String, Variable)] -> Ty @ text shared, constructors shared
without_lifetime : &str -> &str @ text owned
split_arrow : &str -> Option<usize> ! none @ text shared
split_arguments : &str -> &[(String, Variable)] -> Vec<Ty> @ body shared, constructors shared
