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
hash vh1:9c3ce0800b424864f18a5086e5c691f3df18b23aa519fe1191bfd3535b1a9127 binder
hash vh1:37cf1cd7a2e5e692937627ed5d380324ccc21d034bb5a5f7a3bcc50d942b5ae2 where_text
hash vh1:384fdbe9f783fd64203777374c46c73d0e0022592b9113f898e24d12c2c35ecd type_vars
hash vh1:2cb3dee3efdf0e7351fb3bf86f44d436427434bdc0bc7de9cf6b8db847f62eb6 rename_vars
hash vh1:ae0c95cda2b352bd7575f53e49623705302dc7686c6deb39e34ba527e84c670e impl_header
hash vh1:a19cdb3c792588e0da825bd271cdd293e9e72978a1eec8a24094e15c007c249c lift_instance
