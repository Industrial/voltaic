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
hash vh1:d9aba1af9cb51f5a3b3e27f7d5baf143fdb89ef6f2688742450e6cf20db66271 holed_signature
hash vh1:157426006271574cd9603f059674f902febd63b759bd050b3f0e166672f971ed opened
hash vh1:6b2f54e82e12502cbaf2cfa780c70a851cf92551002801583e6ea1a1badc1d8d read
hash vh1:291912e00cb5ce6167c0c990ed022e6417050967fba62771243b166b5a80c88e read_under
hash vh1:8555f4fd834648b2e0251809fde56aad46c03ea3dce3c1e74809660b47a42b17 from_text
hash vh1:a61e271e64b26a5c692c8b76e18bf40e3f1f0fffea7764f62f1fa8466175631f from_text_under
hash vh1:0e330b056fd12706c3018dd13de486ee3c68ec17f335e4a3ac5690aa1db8623a impl_bound
