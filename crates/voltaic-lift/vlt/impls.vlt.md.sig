# voltaic interface 1.0 — generated, do not edit
edition 4.0
binder : &str -> &syn::Generics -> Result<String, String> ! fail String @ source shared, generics shared
where_text : &str -> &syn::Generics -> Result<String, String> ! fail String @ source shared, generics shared
type_vars : &syn::Generics -> Result<Vec<(String, String)>, String> ! fail String @ generics shared
rename_vars : &str -> &[(String, String)] -> String ! mut out @ text shared, vars shared
simple_args : &syn::PathSegment -> Result<Vec<String>, String> ! fail String @ segment shared
head_path : &syn::Path -> Result<(String, Vec<String>), String> ! fail String + mut args @ path shared
impl_header : &syn::ItemImpl -> String @ i shared
lift_instance : &str -> &Forced -> &syn::ItemImpl -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut args + mut first + mut from + mut seen @ source shared, forced shared, i shared, hatches shared
member_fn : &str -> &Forced -> &syn::ImplItemFn -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut seen @ source shared, forced shared, f shared, hatches shared
member_type : &str -> &syn::ImplItemType -> Result<Vec<String>, String> ! fail String @ source shared, t shared
member_const : &str -> &syn::ImplItemConst -> Result<Vec<String>, String> ! fail String @ source shared, c shared
with_it : Vec<String> -> Vec<String> ! mut seen @ lines shared
hash vh1:46c4485cb4fb2bb3f6f18512cabff9e839df6ebcba98e35d5db1ffc4abb5b46c binder
hash vh1:89ca4c2c80856656c09396bda0fec8b6c7c36823c30fff525c42b20f3c76e0d5 where_text
hash vh1:89435659bb730a7d0a7cb9082296ad52bca2e762b88ff70bda0e85018839d511 type_vars
hash vh1:3e56f269871fc4c9c965241cea6c10234e5c41813387435644dfa6715e37c86d rename_vars
hash vh1:95e206dfe9a0978908f5fc580e674824ec1aff1eff02e9ddec16b2cc74a9fbca impl_header
hash vh1:a0207ac16254ba6e0e0a5fee87d6232c507463265e33fc641adb3a515b022dcb lift_instance
