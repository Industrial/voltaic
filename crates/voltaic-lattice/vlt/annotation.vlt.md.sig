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
hash vh1:39f40d539eeeef1d86f783501a99a82eda07f12bff0146d7c32dabb5793000ae write_type
hash vh1:349dd6aca64e898743d70a6d309146af63698edbfb9c571e6ae8e891e178086e type_variables
hash vh1:7e402967fb7d23778d20f8cf4aee378fbb3b009987141cd58436c0e572f19246 with_owner
hash vh1:9b27b1c91bc8affd0e37a3cc1f76804a9ac96a95dd60ffd2e06e819dc9e75632 has_wildcard
hash vh1:97bbc7b8a21f5f4158436e36a260edc43c03fd254c3a7369c5c140506fb9d3fa holed_signature
hash vh1:79ab9012bcd24ba1036054e076511cab5a9dd95ffaf97c2a32ff312ef0366c1f opened
hash vh1:01e3e2a965a389b19023f3795300a8b23d2de8ce4734448c1f56d0e1bb85b106 read
hash vh1:5442659b5eb402af0e2a020d29f81a3e86d7ec33788964f5dd4c4494162521db read_under
hash vh1:f7bcb6cbe0c3151df6f5c2c1a66d9c4d77d87953c31c6ecda964005c7641d856 from_text
hash vh1:37602f8b9330b7a8e86f91d3002cec0e588e718d12d5343f3189b4da6aaa2b72 from_text_under
hash vh1:c87a3b34eeea9bffb4f4f0d1ba053a96c786f8ed4c8e2e192db72e4c46749b36 impl_bound
