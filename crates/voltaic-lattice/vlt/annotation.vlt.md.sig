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
hash vh1:414b24800a1295d1197a0d454046600824ac17700c098ed55e01f047ade50458 write_type
hash vh1:349dd6aca64e898743d70a6d309146af63698edbfb9c571e6ae8e891e178086e type_variables
hash vh1:812f0d2f5ab2b1c03b88775500152e86f7e80d8e6ab04385b3da4e13259d1935 with_owner
hash vh1:9b27b1c91bc8affd0e37a3cc1f76804a9ac96a95dd60ffd2e06e819dc9e75632 has_wildcard
hash vh1:22ea6cf697ab8603917f8aacddbc3c65a96a2af0ad246ab61d258c1f3d2521e6 holed_signature
hash vh1:c019567b6ec8e3e27cee7c38ceb843acb32ff62f514676b56a0903654df105f4 opened
hash vh1:460dbe2f6a25f9b738c8f5b4030dd11264cb299c9507b1c289ed7640526a8d24 read
hash vh1:ba43ba3c58dccfbf8744b8ef8e28d73f128c6933b95db51b413be7382e1c0f5e read_under
hash vh1:6fdb5afa18c149aa04ba535680e8852c86ad4c3b5fb50b7b0f4dda11c668f843 from_text
hash vh1:f21f2805f437964b8ee9e513de8442a8ee9329a204ee7d07a978a8ab9a7f5720 from_text_under
hash vh1:0e330b056fd12706c3018dd13de486ee3c68ec17f335e4a3ac5690aa1db8623a impl_bound
