# voltaic interface 1.0 — generated, do not edit
edition 4.0
write_type : &Ty -> Option<String> ! none + diverge @ t shared
type_variables : &voltaic_ast::Signature -> Vec<String> ! mut depth + mut name + mut previous @ sig shared
with_owner : &Ty -> &str -> Ty ! diverge @ t shared, owner shared
has_wildcard : &Ty -> bool ! diverge @ __vlt_a0 shared
holed_signature : &voltaic_ast::Signature -> bool @ sig shared
opened : &Ty -> &mut crate::store::Store -> Ty ! diverge @ t shared, store shared
read : &TypeExpr -> Ty ! mut built + mut depth + mut index + mut start + diverge @ written shared
read_under : &TypeExpr -> &[(String, Variable)] -> Ty ! mut built + mut depth + mut index + mut start + diverge @ written shared, constructors owned
from_text : &str -> Ty ! mut built + mut depth + mut index + mut start + diverge @ text shared
from_text_under : &str -> &[(String, Variable)] -> Ty ! mut built + mut depth + mut index + mut start + diverge @ text shared, constructors owned
associated : &str -> Option<(&str, &str)> ! none + mut depth + mut index + diverge @ body shared
impl_bound : &str -> Option<(&str, &str)> ! none @ name shared
closure_arguments : &str -> Option<&str> ! none + mut depth @ text shared
balanced : &str -> bool ! mut depth @ text shared
without_lifetime : &str -> &str @ text owned
split_arrow : &str -> Option<usize> ! none + mut depth + mut index + diverge @ text shared
split_arguments : &str -> &[(String, Variable)] -> Vec<Ty> ! mut built + mut depth + mut index + mut start + diverge @ body shared, constructors shared
has_top_comma : &str -> bool ! mut depth + mut index + diverge @ text shared
closes : &[u8] -> usize -> bool @ bytes shared, index shared
hash vh1:fdb22726ce6801ae7a05d6abb97bfd1b6de632067a80886b84e04904c79089e5 write_type
hash vh1:349dd6aca64e898743d70a6d309146af63698edbfb9c571e6ae8e891e178086e type_variables
hash vh1:7e402967fb7d23778d20f8cf4aee378fbb3b009987141cd58436c0e572f19246 with_owner
hash vh1:9b27b1c91bc8affd0e37a3cc1f76804a9ac96a95dd60ffd2e06e819dc9e75632 has_wildcard
hash vh1:7b421f8f179eda59f05cdfe35a197d6197e6ae911348d73c63ba8d6761a2a4a5 holed_signature
hash vh1:79ab9012bcd24ba1036054e076511cab5a9dd95ffaf97c2a32ff312ef0366c1f opened
hash vh1:82f1f32e2faea0aafeb5e57d16d34ce93ffc2f35d96662c17de84d17eeaa48fd read
hash vh1:cf7fa99cc0fe85edcc61bfc8eebd0d51f280a551b6d53b660130cef1ec8115d1 read_under
hash vh1:f67535ab6d98299dc609815c3128bfe3b60b925a1eb6037882db4afdc572b432 from_text
hash vh1:578bb995234e0e45cf725c5afb3ce648d02c9d79c6ed4cc27fbc71181a4fe803 from_text_under
hash vh1:ccc6acafdc56a4078bb7655c13affd44dee27729c22807af082943878bcd4361 impl_bound
