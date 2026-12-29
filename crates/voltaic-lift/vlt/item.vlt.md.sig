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
hash vh1:05fcb241b38f9d9269b7021b0ccdcd03c216a6874e460e03442bed6aefc82988 lift_attrs
hash vh1:f629e9a9dd3f7c20e82227a57d3f8be3294e03d7d777cffa1e17a936f428da5a has_derive
hash vh1:67e3cf2aa6fd8f74d7cf01d436e60aef38821625df956b152740a28ac69465a4 attrs_end
hash vh1:c189fa9394f91fdd52ca7b05310a0967bc9c9910b3289d39f2042ee5c90c2686 returned
hash vh1:ac8c93f4c7215a0cfcf4ccd203ac5a862ab2f458e945b284e5b7fbed98ddbff4 lift_fn
hash vh1:d8f325e1676e44163a82ba91e07c1ab8db66a41879b560c498b575e9c136fd1e lift_data
hash vh1:196f5639ce460ba13d3fc94d830e13fe9b5a672eb7c13d03d9b636b5cd73cd43 impl_type
hash vh1:e03bb280b0eac30b0f22c91a344d338fe16a22a1192be65333b03955b7d190a7 lift_impl
hash vh1:a014c4a1f2684974aef0bdde3a2e30cea781e065cf3e0e1e503128a4a329f014 lift_use
hash vh1:28e2e7e8dc2efaabc35160569a0a4179b865156f48606ba389a48b61ab79dcd7 lift_const
hash vh1:b447031f63a6eb639f877dfe5c02b5e85cbf5931823a15dc2d4934b3a336c7f4 lift_alias
hash vh1:2bd258d2507d545826b5f34921efb1edb1d75082929702585365b671a6dc49ec as_item
