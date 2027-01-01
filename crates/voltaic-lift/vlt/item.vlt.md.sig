# voltaic interface 1.0 — generated, do not edit
edition 4.0
visibility : &syn::Visibility -> Result<String, String> ! fail String @ vis shared
lift_attrs : &str -> &[syn::Attribute] -> usize -> Result<Vec<String>, String> ! fail String @ source shared, attrs shared, indent shared
lift_attr : &str -> &syn::Attribute -> &str -> Result<String, String> ! fail String @ source shared, attr shared, pad shared
attr_words : &str -> &str -> Result<Vec<String>, String> ! fail String @ inner shared, text shared
has_derive : &[syn::Attribute] -> bool @ attrs shared
attrs_end : &[syn::Attribute] -> usize -> usize @ attrs shared, start owned
no_generics : &syn::Generics -> Result<(), String> ! fail String @ generics shared
signature_markers : &syn::Signature -> Result<String, String> ! fail String @ sig shared
returned : &syn::ReturnType -> Result<(String, bool), String> ! fail String @ output shared
is_unit : &syn::Type -> bool @ __vlt_a0 shared
inherited : &syn::Visibility -> bool @ __vlt_a0 shared
default_safety : &syn::Safety -> bool @ __vlt_a0 shared
params : &syn::Signature -> Result<Params, String> ! fail String + mut receiver @ sig shared
receiver_mode : &syn::Receiver -> Result<String, String> ! fail String @ r shared
typed_param : &syn::PatType -> Result<(String, String), String> ! fail String @ t shared
lift_fn : &str -> &Forced -> &syn::ItemFn -> String -> usize -> bool -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut receiver @ source shared, forced shared, f shared, name shared, indent shared, member shared, hatches shared
lift_data : &str -> &syn::Item -> Option<&Members> -> &[String] -> Result<Vec<String>, String> ! fail String @ source shared, item shared, members shared, blocks shared
data_head : &str -> &syn::Item -> Result<Vec<String>, String> ! fail String @ source owned, __vlt_a1 shared
data_struct : &str -> &syn::ItemStruct -> Result<Vec<String>, String> ! fail String @ source shared, s shared
tuple_field : &syn::Field -> &[(String, String)] -> Result<String, String> ! fail String @ field shared, vars shared
named_field : &syn::Field -> &[(String, String)] -> Result<String, String> ! fail String @ field shared, vars shared
data_enum : &str -> &syn::ItemEnum -> Result<Vec<String>, String> ! fail String @ source shared, e shared
enum_variant : usize -> &syn::Variant -> &[(String, String)] -> Result<String, String> ! fail String @ index shared, variant shared, vars shared
variant_fields : &syn::Fields -> &[(String, String)] -> Result<String, String> ! fail String @ fields shared, vars shared
field_part : &syn::Field -> &[(String, String)] -> Result<String, String> ! fail String @ field shared, vars shared
impl_type : &syn::ItemImpl -> Option<String> ! none @ i shared
lift_impl : &str -> &Forced -> &syn::ItemImpl -> &mut Vec<Hatch> -> Result<Members, String> ! fail String + mut done + mut from + mut receiver + mut seen_signature @ source shared, forced shared, i shared, hatches shared
method : &syn::ImplItem -> Option<&syn::ImplItemFn> ! none @ __vlt_a0 shared
impl_method : &syn::ImplItem -> Result<&syn::ImplItemFn, String> ! fail String @ held shared
plain_name : &syn::ImplItemFn -> Result<String, String> ! fail String @ f shared
past_member : &str -> usize -> std::ops::Range<usize> -> Result<usize, String> ! fail String @ source shared, from shared, range shared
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
hash vh1:d3ba05b3120fa3b5a4d39773e9a9dfe9afe0f282bc61367f47f7de9996ac381c lift_attrs
hash vh1:f629e9a9dd3f7c20e82227a57d3f8be3294e03d7d777cffa1e17a936f428da5a has_derive
hash vh1:67e3cf2aa6fd8f74d7cf01d436e60aef38821625df956b152740a28ac69465a4 attrs_end
hash vh1:60fd6fdbaf4edcb6a0d7a67153dbd6704beef8a1799c8d71e7f259f0006f7e7d returned
hash vh1:ace3ac95274a0504b0b997d41538b578673af531d044df79d262f4c1836d38d2 lift_fn
hash vh1:0d496c4dc5a48de0458cd7e97bec063b58d9f90113d52da0ebc2892c8ab2c476 lift_data
hash vh1:196f5639ce460ba13d3fc94d830e13fe9b5a672eb7c13d03d9b636b5cd73cd43 impl_type
hash vh1:810d9e41f4227848f9ee72bdf7a6c3554c503acdeeecc7500235196132102951 lift_impl
hash vh1:abe7190076782c6571a579eba31e689f896035836138be5886abfe8ea0028bf0 past_member
hash vh1:86e83d184df5e3d0a78ec40cf4e6743a86f1a05d72cb1ff8e224a439b969b727 lift_use
hash vh1:1598d5550f2f48cd5efb49e47635af6efc9f0fb52fc75fe39b31b8b4bd26dc9c lift_const
hash vh1:bf9c739528feafdbdfb46a5ad36c71ad1b6be261ca22d8dbf6f52ea2e60eb48e lift_alias
hash vh1:2bd258d2507d545826b5f34921efb1edb1d75082929702585365b671a6dc49ec as_item
