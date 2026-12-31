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
hash vh1:7f4e8271f99822dd593d6764ac448d5dd74cb49689e081f0201d8013785c267f binder
hash vh1:25912b65bffc766f4f94fe1ef9ce300518adef3616aadb9dc3ea9c78b099bc54 where_text
hash vh1:6035cb90b4ffc7f63b38c6e77169e01d85345ac465341f57c82b89215e0e3f7d type_vars
hash vh1:3e56f269871fc4c9c965241cea6c10234e5c41813387435644dfa6715e37c86d rename_vars
hash vh1:95e206dfe9a0978908f5fc580e674824ec1aff1eff02e9ddec16b2cc74a9fbca impl_header
hash vh1:ba66c57cebdd8bf7fed76a9b26b16c4f73bdd25f027a3aadf0e7d32d2960907d lift_instance
hash vh1:973aae2fddb23d9ac2a1dc1904a2d49b5c9342dfc66ee88fdceb1d541cf84f82 lift_class
