# voltaic interface 1.0 — generated, do not edit
edition 4.0
binder : &str -> &syn::Generics -> Result<String, String> ! fail String @ source shared, generics shared
where_text : &str -> &syn::Generics -> Result<String, String> ! fail String @ source shared, generics shared
type_vars : &syn::Generics -> Result<Vec<(String, String)>, String> ! fail String @ generics shared
type_var : &syn::GenericParam -> Result<(String, String), String> ! fail String @ param shared
rename_vars : &str -> &[(String, String)] -> String ! mut out @ text shared, vars shared
simple_args : &syn::PathSegment -> Result<Vec<String>, String> ! fail String @ segment shared
simple_arg : &syn::GenericArgument -> Result<String, String> ! fail String @ arg shared
head_path : &syn::Path -> Result<(String, Vec<String>), String> ! fail String + mut args @ path shared
impl_header : &syn::ItemImpl -> String @ i shared
lift_instance : &str -> &Forced -> &syn::ItemImpl -> &[String] -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut args + mut first + mut from + mut seen @ source shared, forced shared, i shared, types shared, hatches shared
lift_class : &str -> &Forced -> &syn::ItemImpl -> &[(String, String)] -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut args + mut first + mut from + mut out + mut seen @ source shared, forced shared, i shared, vars shared, hatches shared
type_params : &syn::Generics -> Vec<String> @ generics shared
param_name : &syn::GenericParam -> String @ __vlt_a0 shared
constraints : &syn::Generics -> &[(String, String)] -> Result<Vec<String>, String> ! fail String + mut out @ generics shared, vars shared
param_entries : &syn::GenericParam -> &[(String, String)] -> Result<Vec<String>, String> ! fail String + mut out @ param shared, vars shared
bound_entry : &syn::TypeParamBound -> &str -> &[(String, String)] -> Result<String, String> ! fail String + mut out @ bound shared, low shared, vars shared
instance_members : &str -> &Forced -> &syn::ItemImpl -> bool -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut first + mut from + mut seen @ source shared, forced shared, i shared, receiver shared, hatches shared
member_lines : &str -> &Forced -> &syn::ImplItem -> bool -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut seen @ source owned, forced owned, __vlt_a2 shared, receiver owned, hatches owned
member_fn : &str -> &Forced -> &syn::ImplItemFn -> bool -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut seen @ source shared, forced shared, f shared, receiver shared, hatches shared
member_type : &str -> &syn::ImplItemType -> Result<Vec<String>, String> ! fail String @ source shared, t shared
member_const : &str -> &syn::ImplItemConst -> Result<Vec<String>, String> ! fail String @ source shared, c shared
with_it : Vec<String> -> Vec<String> ! mut seen @ lines shared
hash vh1:2ef3f0baf1485f1d1d10e2593cb6ad0671e47a06f911e65fcecd790ff5437656 binder
hash vh1:ac0d2ab6289e392fd073a9d17eecdcf39c0529284a7df366836287a02e1516e1 where_text
hash vh1:ad4a3c664c0a643a424aed57320a7369320b0ce27ecab11d4d51f09269023e43 type_vars
hash vh1:3e56f269871fc4c9c965241cea6c10234e5c41813387435644dfa6715e37c86d rename_vars
hash vh1:95e206dfe9a0978908f5fc580e674824ec1aff1eff02e9ddec16b2cc74a9fbca impl_header
hash vh1:37c755806f2b454e9d02c762c91e49a0df150f0a7479460df1e7e35b7b208db4 lift_instance
hash vh1:a46f1b296acdf192bcfb22c6ea3586f7141250e59c2824ff099beecf85a669f8 lift_class
