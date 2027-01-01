# voltaic interface 1.0 — generated, do not edit
edition 4.0
binder : &str -> &syn::Generics -> Result<String, String> ! fail String @ source shared, generics shared
where_text : &str -> &syn::Generics -> Result<String, String> ! fail String @ source shared, generics shared
type_vars : &syn::Generics -> Result<Vec<(String, String)>, String> ! fail String @ generics shared
rename_vars : &str -> &[(String, String)] -> String ! mut out @ text shared, vars shared
simple_args : &syn::PathSegment -> Result<Vec<String>, String> ! fail String @ segment shared
head_path : &syn::Path -> Result<(String, Vec<String>), String> ! fail String + mut args @ path shared
impl_header : &syn::ItemImpl -> String @ i shared
lift_instance : &str -> &Forced -> &syn::ItemImpl -> &[String] -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut args + mut first + mut from + mut seen @ source shared, forced shared, i shared, types shared, hatches shared
lift_class : &str -> &Forced -> &syn::ItemImpl -> &[(String, String)] -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut args + mut first + mut from + mut out + mut seen @ source shared, forced shared, i shared, vars shared, hatches shared
type_params : &syn::Generics -> Vec<String> @ generics shared
param_name : &syn::GenericParam -> String @ __vlt_a0 shared
constraints : &syn::Generics -> &[(String, String)] -> Result<Vec<String>, String> ! fail String + mut out @ generics shared, vars shared
instance_members : &str -> &Forced -> &syn::ItemImpl -> bool -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut first + mut from + mut seen @ source shared, forced shared, i shared, receiver shared, hatches shared
member_fn : &str -> &Forced -> &syn::ImplItemFn -> bool -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut seen @ source shared, forced shared, f shared, receiver shared, hatches shared
member_type : &str -> &syn::ImplItemType -> Result<Vec<String>, String> ! fail String @ source shared, t shared
member_const : &str -> &syn::ImplItemConst -> Result<Vec<String>, String> ! fail String @ source shared, c shared
with_it : Vec<String> -> Vec<String> ! mut seen @ lines shared
hash vh1:2ee587472aa1a9fe0f4a02994debbf2a4a485380914af1c487e71b4de53dbaaf binder
hash vh1:d2f28587f64a7bcc38fbdbd5cb5bcaaed862130f59d3b266debca2000585aab6 where_text
hash vh1:8924c6f16e866eb103c42aac28d5460c1d5e40270fb0c3c40690b91c362303e3 type_vars
hash vh1:3e56f269871fc4c9c965241cea6c10234e5c41813387435644dfa6715e37c86d rename_vars
hash vh1:95e206dfe9a0978908f5fc580e674824ec1aff1eff02e9ddec16b2cc74a9fbca impl_header
hash vh1:49f51c107c44d4e0a48988c5e49d62880a289b1914e4027d097a80d770cd1948 lift_instance
hash vh1:74e56af322f6f37e3d3ed4466a5cb65ff7e9be78c4ac9caad7ae4d19747c4e97 lift_class
