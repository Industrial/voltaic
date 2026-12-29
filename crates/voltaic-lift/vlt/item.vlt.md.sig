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
hash vh1:d68f5eaeb17fb387d69ebfd1c4c5fd431ceeb6a35683cf36a19bbc45234295d3 visibility
hash vh1:1b48c3ff066ec7d2cfba9395ae9f2479862d7f39db54797bfb9b951c09167db5 lift_attrs
hash vh1:f629e9a9dd3f7c20e82227a57d3f8be3294e03d7d777cffa1e17a936f428da5a has_derive
hash vh1:67e3cf2aa6fd8f74d7cf01d436e60aef38821625df956b152740a28ac69465a4 attrs_end
hash vh1:67e8ea8bd8815b36e39b473a0e271d8e22650b6b4b77c3298ec8c9a9d6e10fbc returned
hash vh1:e802a361d3b885188f4b41073d4e3ddefd549ccfe1fb437dcdc530e2c6ad2357 lift_fn
hash vh1:365269c1a9a9f58d87e700f2385284715ebb855413824824d48a877613d863b3 lift_data
hash vh1:196f5639ce460ba13d3fc94d830e13fe9b5a672eb7c13d03d9b636b5cd73cd43 impl_type
hash vh1:98d26dc2a325d129f11014d9504d83d961441d6a764ae4710e15840f459ab17e lift_impl
hash vh1:91f3bf99467103ae316c0a0c860c0549edc9d78b92d69e12a756218ebe8ae517 lift_use
hash vh1:c7d9bbe9b9680d0c2730ffc9a23b7ec04c8a6f8baa3091659cd64478c3894283 lift_const
hash vh1:3e5edb0909ba5a70f72ef4280537657c1c4160b535028b474f2da682b75483ed lift_alias
hash vh1:7a8c8f355362a2154d0f06c2a94a469809bbb1e070a5a73533ee3168b83509d7 as_item
