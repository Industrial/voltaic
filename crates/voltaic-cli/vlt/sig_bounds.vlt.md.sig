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
hash vh1:aa060a3a0670548216f3d90b690225b8c21fc5bd76d2d1ee4616b1711653001a assoc_of
hash vh1:8b8347b78b105817b5e4a6d80d839ab34aaa3adfa614e79c2fd4573c8d581993 bounds_of
hash vh1:5297ae4bd258ee763cf431bffd2c80a41b07f100b83d5d65e99a00b97ac90656 bounds_on
hash vh1:e05a0de165b5e5a20db88ad6013b8d6ec7be5bca883b80ef407f1738b054c13c closure_of
hash vh1:9221d572df9f998190d3c517a342177a0e16b254168f704281999ba10a617471 arrow_text
hash vh1:7d6e0f966713660d2f8a515b8bca8a2e1937272918f8b6a0094bfcf147da2686 is_from
hash vh1:a6186c9f911010ad5788f3e94f1b823f8e74479f0384e67cebbdfc97329c42dc converted_from
hash vh1:27c0a5b1f7296ff9ce34fc32945bf4cac1b92b5ef0910d1f8b52d7149b886ce0 trait_text
hash vh1:98572b28e6d45c70e91a317adfbe5cde8ffc473c51c4c4806cd28422cb97d458 is_for
hash vh1:0820ed00fdd35319a2877e17e39f378694f49c7dad9e93f9d1a85485142ef070 trait_reachable
hash vh1:32da77f98fabbcd6f0f762f5911a0f17f2aa851a7bdeb0d124d4b66f6bb721b0 variables_of
hash vh1:c29ff560424008ff869864f64d548c5013b50838f3160565a0e1ac675b5d43e8 function_text
hash vh1:5365803c9c78059f09ab023e722ecc4c4191449c177635b62baf6b250607de2e map_type
hash vh1:b6fc76a58b56021b07096965cec32e1b6f8c3b351a473ef11ff650c82adfbf18 is_primitive_for
hash vh1:0fcc1e0ee7509bc2c59c008569d8a8f8623b1576ac43346b9d4360404bbf2a34 is_generic_slice
hash vh1:59a23b202fc2b85ba345884cca75197201bf8dc2093a450c249d8edd550d234b FAMILY
hash vh1:3267df261713ec7afb1dcf847f9d5e9ab0efd628dfab1cc1aad04e54d33d9442 HIDDEN
hash vh1:fdd63d970d948870ffe12d2f5d0bfe4f191bc342bc9ebb64a07e5eae7df94bf7 is_family
hash vh1:00963d13775ec56593b818700034ab8dd6f727aac978a69238e893ed9e21a4e3 canonical_std
hash vh1:65ce0e024106d27be06c6a2d7110216442d792ad978f6767e7147e2fb488618b convert_family
hash vh1:b605820a325ee80d7130ed279a9e140026e5e273b5c4eef1b6cfbb6a19cdbfc0 SLICE_ANY
hash vh1:4cffb666c6623a1a3e95e24aa0d022c52c543b17cd9300f672c814255f30e7f1 std_version
