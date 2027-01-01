# voltaic interface 1.0 — generated, do not edit
edition 4.0
assoc_of : &Crate -> &rustdoc_types::Impl -> &[String] -> Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Own ! diverge @ krate shared, block shared, variables shared, start shared, reached shared, crate_name shared, family shared
bounds_of : &Generics -> &Type -> Vec<GenericBound> @ generics owned, __vlt_a1 shared
bounds_on : &Generics -> &str -> Vec<GenericBound> @ generics shared, name shared
closure_of : &[GenericBound] -> Option<&GenericArgs> ! none + mut found @ bounds shared
arrow_text : &Crate -> &GenericArgs -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate shared, called shared, variables shared, own shared, reached shared, crate_name shared, family shared
is_from : &Crate -> &rustdoc_types::Path -> bool @ krate shared, named shared
converted_from : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> String ! diverge @ krate shared, named shared, reached shared, crate_name shared, family shared
trait_text : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none @ krate shared, named shared, reached shared, crate_name shared, family shared
is_for : Id -> &Type -> bool @ owner shared, __vlt_a1 shared
trait_reachable : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> bool @ krate shared, named shared, reached shared
variables_of : &Generics -> Option<Vec<String>> ! none @ generics shared
function_text : &Crate -> &Function -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + mut found + diverge @ krate shared, f shared, outer shared, self_text shared, reached shared, crate_name shared, family shared
map_type : &Crate -> &Type -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate owned, t shared, variables owned, self_text owned, reached owned, crate_name owned, family owned
projection_head : &str -> Option<&str> ! none @ name shared
path_text : &Crate -> &rustdoc_types::Path -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate shared, p shared, variables shared, self_text shared, reached shared, crate_name shared, family shared
type_head : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none @ krate shared, p shared, reached shared, crate_name shared, family shared
is_primitive_for : &Crate -> Id -> &Type -> bool @ krate shared, owner shared, for_ owned
is_generic_slice : &Type -> bool @ __vlt_a0 shared
is_type_item : &Crate -> Id -> bool @ krate shared, id shared
is_trait_item : &Crate -> Id -> bool @ krate shared, id shared
is_trait_kind : &ItemEnum -> bool @ __vlt_a0 shared
is_type_kind : &ItemEnum -> bool @ __vlt_a0 shared
is_family : &str -> bool @ name shared
named_in : &str -> &str -> String @ crate_name shared, rel owned
canonical_std : &str -> String @ rel shared
convert_family : &[Crate] -> Converted ! mut at + mut at0 + diverge @ krates shared
provided_rows : &[Provided] -> &[(String, String)] -> Vec<String> @ provided shared, family shared
loose_slice_impls : &Crate -> Vec<Id> @ krate shared
std_version : &str -> String @ written shared
std_traits : &Path -> Vec<(String, Provided)> ! io @ target shared
respelled : &str -> &[(String, Provided)] -> String @ row shared, std shared
FAMILY : &[&str]
HIDDEN : &[&str]
SLICE_ANY : Id
hash vh1:dc461857fc26c514db3b08aad6a52115c58d9c4116ddabc3cae16b59cf964eb8 assoc_of
hash vh1:8e462802e8092bd17b288d71d24eda167b0e57541e464cd107fd30c15832c2d7 bounds_of
hash vh1:2ceb3ce7eb47e614da36628ba1c1b53c4c655e82210954705e638d4b4fb1a5da bounds_on
hash vh1:00f0a4fd9855a68a653041ea20ff62b2db41c042afe51998923a67f656955c63 closure_of
hash vh1:98cb876c39108c399d0b97a70f008a43414993566c99ee3d6ff513a35d5f87ab arrow_text
hash vh1:7d6e0f966713660d2f8a515b8bca8a2e1937272918f8b6a0094bfcf147da2686 is_from
hash vh1:6cf5454624cdfc75af6d43adf27e65cc38afae571031c4596c1d3fbccd398e40 converted_from
hash vh1:45db50e7b6bf42086636cdb21a4057e63b853ed817e7c74c62969316a7e7ad6e trait_text
hash vh1:98572b28e6d45c70e91a317adfbe5cde8ffc473c51c4c4806cd28422cb97d458 is_for
hash vh1:0820ed00fdd35319a2877e17e39f378694f49c7dad9e93f9d1a85485142ef070 trait_reachable
hash vh1:c56abf9843f35a56900466cec3c58b369059bd9b88ce7825fd5cc61f4a88c6ec variables_of
hash vh1:a5161dc45d377bb617f4e5837c4a8eff496e2d9a1aeb37131ff8098a48e20f95 function_text
hash vh1:82483961f5e7e1481decdbb2b1f910d21b9d7abc27d92b43105e64de77e97d2c map_type
hash vh1:cd4397bb473262c4b7353f9fff8fb9c8f5c59606c769b37d81464e043ff00424 is_primitive_for
hash vh1:0fcc1e0ee7509bc2c59c008569d8a8f8623b1576ac43346b9d4360404bbf2a34 is_generic_slice
hash vh1:580300cdc993ce74b6993fa009e446e045745abad3aabaf10acd98756ed1540f FAMILY
hash vh1:4a7eb0a2eae1353e8b6f61d5fc1f14735ecd29086726eecf6ae4686c65c37444 HIDDEN
hash vh1:8f2ef340736b553c7d91e815a76350c9e45ba623184fe4b604d6af6d73a50ead is_family
hash vh1:bc43884054c3bb252e6b5d8d4a233a510ecefc24cf98568d85b629aadc0760e9 canonical_std
hash vh1:40c6825c2af70b91cbba7ce4c14d8f65dcb6b6c5023aa4e2702ed2da378dd2e5 convert_family
hash vh1:30b056b64ad09947b7de4a529dc60738eb79f384dce22bd029b09128f29c5210 SLICE_ANY
hash vh1:8351ea7b70b77731bde8d91e09ef3783b3a80f2bde88fcbf9c22bc9657e763af std_version
hash vh1:2d0d8c923b744db1d72a63128f3d307bba0f851672054808602a6fe68a7a3600 std_traits
hash vh1:a4b2b515f95973fa862423472cfa9319e5b7abedfdc2ad42a94daf43ebb010bf respelled
