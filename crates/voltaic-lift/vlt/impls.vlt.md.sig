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
hash vh1:859e46ca3414a0e8b7a2fd1d7e8e25f6a262a2ef7a9dc21db48f3e1109021ca0 binder
hash vh1:738c19fe5c5445b86e60f2c6d0b2f3d95429dd354d6af1011e4b14cdb2b32fda where_text
hash vh1:6035cb90b4ffc7f63b38c6e77169e01d85345ac465341f57c82b89215e0e3f7d type_vars
hash vh1:3e56f269871fc4c9c965241cea6c10234e5c41813387435644dfa6715e37c86d rename_vars
hash vh1:95e206dfe9a0978908f5fc580e674824ec1aff1eff02e9ddec16b2cc74a9fbca impl_header
hash vh1:8fffae1e28147a437dc5cca02d4c5cb368edc2f7090b39e0008ad01639d012ca lift_instance
