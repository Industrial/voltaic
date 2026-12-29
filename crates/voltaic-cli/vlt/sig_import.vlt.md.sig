# voltaic interface 1.0 — generated, do not edit
edition 4.0
of : String -> bool -> Own @ text owned, schemed owned
sig_import : &[String] -> Result<(), String> ! fail String + io + mut cached + mut depth + mut failed + mut imported + mut index + mut out + mut plain + mut previous + mut refused + mut rows + mut std_dir + mut std_only + mut with_std + diverge @ args shared
convert_files : &[PathBuf] -> &Path -> bool -> Result<(), String> ! fail String + io + mut depth + mut previous + mut refused + mut rows + diverge @ files shared, target shared, plain shared
import_locked : &Path -> &Path -> bool -> Result<(), String> ! fail String + io + mut cached + mut depth + mut failed + mut imported + mut previous + mut rows + diverge @ root shared, target shared, plain shared
convert_one : &Path -> &Path -> bool -> Result<String, String> ! fail String + io + mut depth + mut previous + mut rows + diverge @ json shared, target shared, plain shared
read_crate : &Path -> bool -> Result<Crate, String> ! fail String + io @ json shared, plain owned
std_json_dir : Option<PathBuf> ! none + io
import_std : &Path -> &Path -> bool -> Result<String, String> ! fail String + io @ dir shared, target shared, plain shared
default_std : &Path -> bool -> () ! io @ target shared, plain shared
pinned_std_file : Option<String> ! none + io
refusal : &str -> u64 -> bool -> String @ shown shared, found shared, plain owned
convert : &Crate -> &[(String, Provided)] -> Converted ! mut depth + mut previous + mut rows + diverge @ krate shared, std shared
visit : &Crate -> Id -> &str -> &str -> u32 -> &mut Vec<(Id, String)> -> () ! diverge @ krate shared, id owned, prefix shared, named shared, depth shared, reached shared
joined : &str -> &str -> String @ prefix shared, name shared
rows_of : &Crate -> &Item -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec<String> ! diverge @ krate shared, item shared, path shared, reached shared, crate_name shared, tables shared
impl_rows : &Crate -> Id -> &[Id] -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec<String> ! diverge @ krate shared, owner shared, impls shared, path shared, reached shared, crate_name shared, tables shared
provided_in : &Crate -> &[(Id, String)] -> &str -> &[(String, String)] -> Vec<(String, String, Option<String>, Option<String>)> ! diverge @ krate shared, reached shared, crate_name shared, family shared
filled : &str -> &Own -> Option<String> ! none + mut text + diverge @ template shared, own shared
method_rows : &str -> &[Method] -> Vec<String> @ path shared, methods shared
positions_of : &Type -> Vec<String> @ for_ shared
schemed : &Crate -> &rustdoc_types::Impl -> &[String] -> String -> &[(Id, String)] -> &str -> &[(String, String)] -> Own @ krate shared, block shared, outer shared, self_text shared, reached shared, crate_name shared, family shared
scheme_text : &Crate -> &Function -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate shared, f shared, outer shared, own shared, reached shared, crate_name shared, family shared
equated_of : &Generics -> &[String] -> &[String] -> Vec<(String, String)> @ generics shared, variables shared, placed shared
item_equation : &GenericBound -> Option<&Type> ! none @ bound shared
equated_variable : &Type -> Option<(String, bool)> ! none @ ty shared
closures_of : &Crate -> &Generics -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Vec<(String, String)> @ krate shared, generics shared, variables shared, own shared, reached shared, crate_name shared, family shared
lettered : &str -> &[(String, String)] -> String ! diverge @ text shared, table shared
swapped : &str -> &[(String, String)] -> String @ word shared, table shared
is_word : char -> bool @ c shared
shifted : &str -> usize -> Option<String> ! none + mut at + diverge @ text shared, by shared
is_scheme : &str -> bool ! mut depth + mut previous @ text shared
is_deref : &Crate -> &rustdoc_types::Path -> bool @ krate shared, named shared
deref_row : &Crate -> &rustdoc_types::Impl -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none @ krate shared, block shared, placed shared, own shared, reached shared, crate_name shared, family shared
derefed : &[String] -> Vec<String> ! mut depth + mut previous + diverge @ rows shared
owner_of_row : &str -> Option<String> ! none @ row shared
deref_source : &str -> Option<(String, String)> ! none @ target shared
inherited : &str -> &[String] -> &[String] -> &str -> &str -> Vec<String> ! mut depth + mut previous + diverge @ owner shared, lines shared, own shared, source shared, letter shared
PRELUDE : &[&str]
LETTERS : &str
CLOSURES : &[&str]
SELF_MARK : &str
DEREF_MARK : &str
DEREF : &str
Converted.name field
Converted.version field
Converted.text field
Own.text field
Own.assoc field
Own.schemed field
Own.equated field
Own.of method
hash vh1:540957471ef7c7407270ae42accd1e12e40825f3089d4a469b346748bb924555 PRELUDE
hash vh1:273d47d03cf4c6a0e58f7e1b311fa6cfe85e1d3e3b78f556d3d2783b3a8806c6 LETTERS
hash vh1:2626db096c8c31f86e93aebe13c5890300d87e305c6967f151c12ed956b29dc3 Converted
hash vh1:02b90a5dcc5e44073902fada75ecf496ca6966f48557ec9d047ebdfc0b73da05 CLOSURES
hash vh1:eb0fef78f85233172f04b912d46de00d9d312590811f71310a2257894660cc57 Own
hash vh1:aa3a4b53fbf88b3ae0b630465815421d4f188c79fdb116218d46b01bed3eaf24 Own::of
hash vh1:059b0f9e04fdbd6d45e2109dc313052bdf44442afb93b9faa6c3378bae1a467d sig_import
hash vh1:3b526df9bdf38a886d1dffe14974b87c7a84ad09771c1426ac8ef14388508c2b convert_one
hash vh1:90bbdc48e9dd67c87b820890a97c349f4b64516152d1240d8ad6e78df5cab3cb std_json_dir
hash vh1:509c8f0aae84094c62e523ef1eca6af77ce8835cb60fabe2f6f5a7817ef8200b import_std
hash vh1:37dc29de6e9a7823e0916350bb284df07de91a2c10afd73ea687167c532ae860 pinned_std_file
hash vh1:5b947883b3186d3be4ee8faa0c7a75a523edef5954d05d07a0dcd9e71edbc1a4 convert
hash vh1:0de8e39133a45dbe20ed66666b1c03179b1a68214d7686b64b586e0b7c40c7a8 visit
hash vh1:8db14d431347a10869e067e5026c148a21886e13b227f5fd66a597eb60ea64a6 rows_of
hash vh1:e9dd705cb60404bc00bdd77bdb3015cf886a3ea9529b268fe11e1256ecac1644 impl_rows
hash vh1:ec9be0676db4aecb6e227338e58ec3aede9550f2e4a3718b6eb7b5a7240d497e Method
hash vh1:eec31f10ff7d5fd7977b34c3b1d10d317f0f9bca79e922de37e201d15a842d7f Provided
hash vh1:b6428a4058dc1d1aa75f794c9f6d956cdedd78207a698ee3d67b78748ecf001c SELF_MARK
hash vh1:d9bc67cf9a4608a6d76a3db3c688ab2cee00deb6f9a5238c6f54fd10e6528247 provided_in
hash vh1:46372efc607501563b6caa925e27a9281899d530bdbe70744e77e3650052a73d filled
hash vh1:acfce898f93f05dadff6901d3c74e768634217686d28517147d3e6746cc16438 scheme_text
hash vh1:2ab02d697ea92d27f5d3f59f056e427c0f913445691ac3d1833afac57177a5c9 lettered
hash vh1:c98b706b8d2f9e1b52775e96a5250f09a9972ffed3445a2f540542bf67fb74e3 shifted
hash vh1:20600868cf600b384251aab750a46c613954ea78d3c5a960380baa6b947eb30e is_scheme
hash vh1:91d9455bb4a960ab2326300aa39031a789d350e25749d567b7b84066ab8ea0cb DEREF_MARK
hash vh1:a4b2c17627658fb43a51d01bd19481934fb59686db4869acafd5ad96dc4a98b2 DEREF
hash vh1:557824e27ad0da2ddc51a7c23a029697f642d0c9354a50463a8b9c728313f102 derefed
