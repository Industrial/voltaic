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
hash vh1:8765697c02f55d04a3c63b5a7b4652536e7e931c73ae90a4cb0c110d802b69c8 sig_import
hash vh1:37cf3d22b8d5b6e8753d2aa0eab9a23dd10024ea8db54c70d98773e1668d3a2e convert_one
hash vh1:90bbdc48e9dd67c87b820890a97c349f4b64516152d1240d8ad6e78df5cab3cb std_json_dir
hash vh1:610776cd6d15699a58b9b96604314ecbab1989e0cf9157dd1db968bf0361c7ed import_std
hash vh1:16739f84327f7ddcfb2b6f3cb90d922a233fa106a76204e35a945a66f6e77126 pinned_std_file
hash vh1:cbeb1e3c8ae58cd468b5595ffd4b080e9d09d7df572997c03c36b400dfced74c convert
hash vh1:887da424a0b5bddefaa4526cf310aff72ed54ca2754b2620c8f28e468007a79a visit
hash vh1:1f4dd43465b3b1a301c38519090009a203d0a400f2f8339dab2aba853fc808c4 rows_of
hash vh1:c940d5b48c906090a3e98138f2338d176ae00da948ad549a794e326cca156623 impl_rows
hash vh1:ec9be0676db4aecb6e227338e58ec3aede9550f2e4a3718b6eb7b5a7240d497e Method
hash vh1:eec31f10ff7d5fd7977b34c3b1d10d317f0f9bca79e922de37e201d15a842d7f Provided
hash vh1:b6428a4058dc1d1aa75f794c9f6d956cdedd78207a698ee3d67b78748ecf001c SELF_MARK
hash vh1:b7e7a0e8884ad223308b16dcf7f341de280ba16195ae5799551a4b1c4a1132ae provided_in
hash vh1:46372efc607501563b6caa925e27a9281899d530bdbe70744e77e3650052a73d filled
hash vh1:21d5183cb96ccfadcbc35779fdc4ae06aaad68a62d99f180cea71d3ebcbb403b scheme_text
hash vh1:cf12ccab1879f90bd832ee75f5dfcc0156c677f8f9fa0ed12a6b3357f61c5556 lettered
hash vh1:6ee101d6ae189528c8f5a9e801f001d6837f63ea2ebfc7d781604f187072eecd shifted
hash vh1:20600868cf600b384251aab750a46c613954ea78d3c5a960380baa6b947eb30e is_scheme
hash vh1:91d9455bb4a960ab2326300aa39031a789d350e25749d567b7b84066ab8ea0cb DEREF_MARK
hash vh1:a4b2c17627658fb43a51d01bd19481934fb59686db4869acafd5ad96dc4a98b2 DEREF
hash vh1:b3dae6762a0aea5dd45fb06c8be2444cf2bdf0fc4305441569d5ad19afe6e059 derefed
