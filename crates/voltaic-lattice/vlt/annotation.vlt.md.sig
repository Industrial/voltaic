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
from_text_under : &str -> &[(String, Variable)] -> Ty ! mut built + mut depth + mut index + mut start + diverge @ text shared, constructors shared
associated : &str -> Option<(&str, &str)> ! none + mut depth + mut index + diverge @ body shared
impl_bound : &str -> Option<(&str, &str)> ! none @ name shared
closure_arguments : &str -> Option<&str> ! none + mut depth @ text shared
balanced : &str -> bool ! mut depth @ text shared
without_lifetime : &str -> &str @ text owned
split_arrow : &str -> Option<usize> ! none + mut depth + mut index + diverge @ text shared
split_arguments : &str -> &[(String, Variable)] -> Vec<Ty> ! mut built + mut depth + mut index + mut start + diverge @ body shared, constructors shared
has_top_comma : &str -> bool ! mut depth + mut index + diverge @ text shared
closes : &[u8] -> usize -> bool @ bytes shared, index shared
hash vh1:53362866567cf41606ed8c59503dc38e64a707e6d7a0ec8959ab331ac8fffd84 write_type
hash vh1:349dd6aca64e898743d70a6d309146af63698edbfb9c571e6ae8e891e178086e type_variables
hash vh1:fd6d74ce07c2cb4c95dbdb14ad91c8a0fa6fbc303d4644a66f4d16e6f195ec6c with_owner
hash vh1:9b27b1c91bc8affd0e37a3cc1f76804a9ac96a95dd60ffd2e06e819dc9e75632 has_wildcard
hash vh1:85e58b5612e054b2210b5711cd01f185603c56db909e940147fefa4bfb81f844 holed_signature
hash vh1:157426006271574cd9603f059674f902febd63b759bd050b3f0e166672f971ed opened
hash vh1:96f9b1094856275e73e99888aee233d72ec59cc468561e332323041f2c258ae9 read
hash vh1:1135d731a98dc531df05e3768a51317a0778834b01c04893fc4111cccd22b7c9 read_under
hash vh1:3caa1e5dee45f5d5e0e809f58cc123c6d3871d5fb5979a671c4921f958d57fc9 from_text
hash vh1:81eac7074da2d9d234e03862e206456289f390a38afb984f1054876443e0c7f8 from_text_under
hash vh1:0e330b056fd12706c3018dd13de486ee3c68ec17f335e4a3ac5690aa1db8623a impl_bound
