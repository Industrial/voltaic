# voltaic interface 1.0 — generated, do not edit
edition 4.0
visibility : &syn::Visibility -> Result<String, String> ! fail String @ vis shared
lift_attrs : &str -> &[syn::Attribute] -> usize -> Result<Vec<String>, String> ! fail String @ source shared, attrs shared, indent shared
has_derive : &[syn::Attribute] -> bool @ attrs shared
attrs_end : &[syn::Attribute] -> usize -> usize @ attrs shared, start owned
no_generics : &syn::Generics -> Result<(), String> ! fail String @ generics shared
signature_markers : &syn::Signature -> Result<String, String> ! fail String @ sig shared
returned : &syn::ReturnType -> Result<(String, bool), String> ! fail String @ output shared
is_unit : &syn::Type -> bool @ __vlt_a0 shared
inherited : &syn::Visibility -> bool @ __vlt_a0 shared
default_safety : &syn::Safety -> bool @ __vlt_a0 shared
params : &syn::Signature -> Result<Params, String> ! fail String + mut receiver @ sig shared
lift_fn : &str -> &Forced -> &syn::ItemFn -> String -> usize -> bool -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut receiver @ source shared, forced shared, f shared, name shared, indent shared, member shared, hatches shared
lift_data : &str -> &syn::Item -> Option<&Members> -> Result<Vec<String>, String> ! fail String @ source shared, item shared, members shared
data_struct : &str -> &syn::ItemStruct -> Result<Vec<String>, String> ! fail String @ source shared, s shared
data_enum : &str -> &syn::ItemEnum -> Result<Vec<String>, String> ! fail String @ source shared, e shared
variant_fields : &syn::Fields -> &[(String, String)] -> Result<String, String> ! fail String @ fields shared, vars shared
impl_type : &syn::ItemImpl -> Option<String> ! none @ i shared
lift_impl : &str -> &Forced -> &syn::ItemImpl -> &mut Vec<Hatch> -> Result<Members, String> ! fail String + mut done + mut from + mut receiver + mut seen_signature @ source shared, forced shared, i shared, hatches shared
method : &syn::ImplItem -> Option<&syn::ImplItemFn> ! none @ __vlt_a0 shared
receiver_form : Vec<String> -> &str -> Vec<String> ! mut done + mut seen_signature @ lines shared, ty shared
lift_use : &syn::ItemUse -> Result<Vec<String>, String> ! fail String + diverge @ u shared
use_tree : &syn::UseTree -> Result<String, String> ! fail String + diverge @ tree shared
lift_const : &str -> &syn::ItemConst -> Result<Vec<String>, String> ! fail String @ source shared, c shared
lift_alias : &str -> &syn::ItemType -> Result<Vec<String>, String> ! fail String @ source shared, t shared
as_item : &syn::ImplItemFn -> syn::ItemFn @ f shared
Members.ty field
Members.under field
Members.top field
Params.types field
Params.names field
Params.receiver field
hash vh1:6268522d05c256e0689919a519ae5f5de544485b86b595f46ccc22a1d151a379 Members
hash vh1:ff7166189dfd43e4835936c4d719af478f9c893002ed945ffb1a66a8458fd1ca visibility
hash vh1:4abe50152e689d3963b2aeb661da9681b7d0e549753e5ae2ad0174902a0c4c3a lift_attrs
hash vh1:f629e9a9dd3f7c20e82227a57d3f8be3294e03d7d777cffa1e17a936f428da5a has_derive
hash vh1:67e3cf2aa6fd8f74d7cf01d436e60aef38821625df956b152740a28ac69465a4 attrs_end
hash vh1:6f0c82ed1d1c6f6651eb2fc042877229c6808a8793506c18ea9de59089f07dfc returned
hash vh1:2bff738291de18acdd67655b080568004a9385986ca6d49a45c856f894b48238 lift_fn
hash vh1:df857230dc00cd5c7a7271236e6fac65977e7b1a0909e22a07bab9d31bb3afa3 lift_data
hash vh1:196f5639ce460ba13d3fc94d830e13fe9b5a672eb7c13d03d9b636b5cd73cd43 impl_type
hash vh1:e2d48d59a71134140d7c706c3bb42aa132d0c60c9cc0d45bb360ca63babf9ada lift_impl
hash vh1:7fc5e0c7b84ab79e0e1241cab4a71eb53c6e13185bf0d1bc59752a849a7d34a0 lift_use
hash vh1:49e67999642806a9c0cd21620b92d8ae058d3b2f1e21a09c482f28dd61cf6fbf lift_const
hash vh1:3ab48370ac9e15bad343db5981fdbb7ef7d52ec30ed0777b31a7d6ff090cdb8e lift_alias
hash vh1:2bd258d2507d545826b5f34921efb1edb1d75082929702585365b671a6dc49ec as_item
