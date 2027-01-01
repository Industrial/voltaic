# voltaic interface 1.0 — generated, do not edit
edition 4.0
of : String -> bool -> Own @ text owned, schemed owned
sig_import : &[String] -> Result<(), String> ! fail String + io + mut cached + mut depth + mut failed + mut found + mut imported + mut index + mut out + mut plain + mut previous + mut refused + mut std_dir + mut std_only + mut with_std + diverge @ args shared
convert_files : &[PathBuf] -> &Path -> bool -> Result<(), String> ! fail String + io + mut depth + mut found + mut previous + mut refused + diverge @ files shared, target shared, plain shared
import_locked : &Path -> &Path -> bool -> Result<(), String> ! fail String + io + mut cached + mut depth + mut failed + mut found + mut imported + mut previous + diverge @ root shared, target shared, plain shared
convert_one : &Path -> &Path -> bool -> Result<String, String> ! fail String + io + mut depth + mut found + mut previous + diverge @ json shared, target shared, plain shared
read_crate : &Path -> bool -> Result<Crate, String> ! fail String + io @ json shared, plain owned
std_json_dir : Option<PathBuf> ! none + io
import_std : &Path -> &Path -> bool -> Result<String, String> ! fail String + io @ dir shared, target shared, plain shared
default_std : &Path -> bool -> () ! io @ target shared, plain shared
pinned_std_file : Option<String> ! none + io
refusal : &str -> u64 -> bool -> String @ shown shared, found shared, plain owned
convert : &Crate -> &[(String, Provided)] -> Converted ! mut depth + mut found + mut previous + diverge @ krate shared, std shared
visit : &Crate -> Id -> &str -> &str -> u32 -> &mut Vec<(Id, String)> -> () ! diverge @ krate shared, id owned, prefix shared, named shared, depth shared, reached shared
joined : &str -> &str -> String @ prefix shared, name shared
rows_of : &Crate -> &Item -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec<String> ! mut found + diverge @ krate shared, item shared, path shared, reached shared, crate_name shared, tables shared
impl_rows : &Crate -> Id -> &[Id] -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec<String> ! mut found + diverge @ krate shared, owner shared, impls shared, path shared, reached shared, crate_name shared, tables shared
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
shifted : &str -> usize -> Option<String> ! none + mut at + mut clash + diverge @ text shared, by shared
is_scheme : &str -> bool ! mut depth + mut found + mut previous @ text shared
is_deref : &Crate -> &rustdoc_types::Path -> bool @ krate shared, named shared
deref_row : &Crate -> &rustdoc_types::Impl -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + mut found @ krate shared, block shared, placed shared, own shared, reached shared, crate_name shared, family shared
derefed : &[String] -> Vec<String> ! mut depth + mut found + mut previous + diverge @ rows shared
owner_of_row : &str -> Option<String> ! none @ row shared
deref_source : &str -> Option<(String, String)> ! none @ target shared
inherited : &str -> &[String] -> &[String] -> &str -> &str -> Vec<String> ! mut depth + mut found + mut previous + diverge @ owner shared, lines shared, own shared, source shared, letter shared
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
hash vh1:1fcd55f15399f3d2eaaf936316005de58b47c451070a559b75627eaea6757836 PRELUDE
hash vh1:27ae167b297749af047cbc7b3f4d238acbaea103fc6a22a20f4856f5eec901f6 LETTERS
hash vh1:2626db096c8c31f86e93aebe13c5890300d87e305c6967f151c12ed956b29dc3 Converted
hash vh1:a353104f31380e5fccb47435a3c70f3cf6cada4fa381cdf847b9b592f113dbb4 CLOSURES
hash vh1:eb0fef78f85233172f04b912d46de00d9d312590811f71310a2257894660cc57 Own
hash vh1:aa3a4b53fbf88b3ae0b630465815421d4f188c79fdb116218d46b01bed3eaf24 Own::of
hash vh1:93c12867d4c789df6356a5a345a606cdca69f0644673c28733b629d0bc657c94 sig_import
hash vh1:7c87010e9d948480b9266cf9c46c8e4b9e942daccca8927c51ad64446e298b0c convert_one
hash vh1:90bbdc48e9dd67c87b820890a97c349f4b64516152d1240d8ad6e78df5cab3cb std_json_dir
hash vh1:2a2e8774456d7e85b1d12501f43829f44a6389188024891a52ee3ea1ecb13291 import_std
hash vh1:37dc29de6e9a7823e0916350bb284df07de91a2c10afd73ea687167c532ae860 pinned_std_file
hash vh1:08fdc876dec48b37a914dace684e705a7f0b09376664f7e179a173fc1edf2b89 convert
hash vh1:0de8e39133a45dbe20ed66666b1c03179b1a68214d7686b64b586e0b7c40c7a8 visit
hash vh1:07baa08eb9d54777574621985203a97175e242420ac3f3b4b99b9586d9cca67f rows_of
hash vh1:b34ae84f4d705f6ae80c5b7e492233e5188d5aa0ee6ee47ebf924bd22cba341a impl_rows
hash vh1:ec9be0676db4aecb6e227338e58ec3aede9550f2e4a3718b6eb7b5a7240d497e Method
hash vh1:eec31f10ff7d5fd7977b34c3b1d10d317f0f9bca79e922de37e201d15a842d7f Provided
hash vh1:4ec56db5715f385812cadac598a1854d4498e415323b367ef89590c0654842bb SELF_MARK
hash vh1:01de05ce4bf50339e651631896725a087fa082b4f1b022a66a534d2f3f4781e5 provided_in
hash vh1:7a3a66bfafb1e40c80009169cadef5efdf8514f7a982ac4a29d5f8f609b9663f filled
hash vh1:4305e7d8c7e3e7a4c6319877beac17116d1864d4d9bd8580fe94bc9d3aa5eb6a scheme_text
hash vh1:2ab02d697ea92d27f5d3f59f056e427c0f913445691ac3d1833afac57177a5c9 lettered
hash vh1:bb2ba08b467fd77255d14fae68b8982c6174fef1a9bb8eb411787b9901455ea7 shifted
hash vh1:0bfcb33e352e14b53c0ff530216b0216ddbf4764bc7bc77040b5651e63a1e854 is_scheme
hash vh1:7ba7768da9964e6d7922f7800d5889febcaf2879b14e1cc3836a4c9a1ac87ca5 DEREF_MARK
hash vh1:47766c2b903c9ca4ac5ea673d01953ea2f607726fd55c8e1cf64527370c50b6f DEREF
hash vh1:0c2752995f7bdd0b5d54b6b843977e40eb215f62df3bfb82d28a873968bdff0a derefed
