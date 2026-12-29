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
convert_family : &[Crate] -> Converted ! mut at + mut at0 + mut rows + diverge @ krates shared
provided_rows : &[Provided] -> &[(String, String)] -> Vec<String> @ provided shared, family shared
loose_slice_impls : &Crate -> Vec<Id> @ krate shared
std_version : &str -> String @ written shared
std_traits : &Path -> Vec<(String, Provided)> ! io @ target shared
respelled : &str -> &[(String, Provided)] -> String @ row shared, std shared
FAMILY : &[&str]
HIDDEN : &[&str]
SLICE_ANY : Id
hash vh1:f11cf9e43b73b3757246df5923aadb5600f2fccc3f6162a04dee3df83ef45efe assoc_of
hash vh1:8e462802e8092bd17b288d71d24eda167b0e57541e464cd107fd30c15832c2d7 bounds_of
hash vh1:2ceb3ce7eb47e614da36628ba1c1b53c4c655e82210954705e638d4b4fb1a5da bounds_on
hash vh1:cf9ab61e05ed52ab1f4cecd36ad9c0e8fc216b25da760059405fe8aea5118373 closure_of
hash vh1:1d44ab536de3883fc47dfb7013f1e8b6c5d3cd029a2929499494e3b317a08540 arrow_text
hash vh1:7d6e0f966713660d2f8a515b8bca8a2e1937272918f8b6a0094bfcf147da2686 is_from
hash vh1:1720a93255e07308e1a1131921e836a1586657678a623762176d79c2d604c2cc converted_from
hash vh1:bb3c159fccfb44d49ffc978ac528583ff5b18075817e11c8c46d1a6ec0ade283 trait_text
hash vh1:98572b28e6d45c70e91a317adfbe5cde8ffc473c51c4c4806cd28422cb97d458 is_for
hash vh1:0820ed00fdd35319a2877e17e39f378694f49c7dad9e93f9d1a85485142ef070 trait_reachable
hash vh1:806defaf0dc9dcd7ae9edd564d451b313fdfd06883898fad53b9c233c830e719 variables_of
hash vh1:1c37dca7a40c9544be9678bba83e8063f014498de524a07328b72e2ad08764c4 function_text
hash vh1:5e93ad7495c1a31bbe6972e577ee856efd0c87fcd88e414d2888e73c1c91d0a6 map_type
hash vh1:879df7edda8c684992ff1c94de53c334279489c598208967f4109823912b3e57 is_primitive_for
hash vh1:0fcc1e0ee7509bc2c59c008569d8a8f8623b1576ac43346b9d4360404bbf2a34 is_generic_slice
hash vh1:59a23b202fc2b85ba345884cca75197201bf8dc2093a450c249d8edd550d234b FAMILY
hash vh1:3267df261713ec7afb1dcf847f9d5e9ab0efd628dfab1cc1aad04e54d33d9442 HIDDEN
hash vh1:fdd63d970d948870ffe12d2f5d0bfe4f191bc342bc9ebb64a07e5eae7df94bf7 is_family
hash vh1:2e50eab57286eb0635b26ccc2181593b133c23114361a8c8f6b1d69cd2e413f2 canonical_std
hash vh1:d87eba88c7bd89426f9b27b14faba518ae35a1ec28f8666452c16c1b57fa55e8 convert_family
hash vh1:a5788e22ce9ec5c91990a3573468d1f20755b0c133d9d59b1b0733fe8200067d SLICE_ANY
hash vh1:82738d6e6150621a5a9ec7825c62f20904556cbc6d64753b1d44d580b782655b std_version
hash vh1:2d0d8c923b744db1d72a63128f3d307bba0f851672054808602a6fe68a7a3600 std_traits
hash vh1:a4b2b515f95973fa862423472cfa9319e5b7abedfdc2ad42a94daf43ebb010bf respelled
