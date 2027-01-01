# voltaic interface 1.0 — generated, do not edit
edition 4.0
of : String -> bool -> Own @ text owned, schemed owned
sig_import : &[String] -> Result<(), String> ! fail String + io + mut cached + mut depth + mut failed + mut imported + mut index + mut out + mut plain + mut previous + mut refused + mut std_dir + mut std_only + mut with_std + diverge @ args shared
convert_files : &[PathBuf] -> &Path -> bool -> Result<(), String> ! fail String + io + mut depth + mut previous + mut refused + diverge @ files shared, target shared, plain shared
import_locked : &Path -> &Path -> bool -> Result<(), String> ! fail String + io + mut cached + mut depth + mut failed + mut imported + mut previous + diverge @ root shared, target shared, plain shared
convert_one : &Path -> &Path -> bool -> Result<String, String> ! fail String + io + mut depth + mut previous + diverge @ json shared, target shared, plain shared
read_crate : &Path -> bool -> Result<Crate, String> ! fail String + io @ json shared, plain owned
std_json_dir : Option<PathBuf> ! none + io
import_std : &Path -> &Path -> bool -> Result<String, String> ! fail String + io @ dir shared, target shared, plain shared
default_std : &Path -> bool -> () ! io @ target shared, plain shared
pinned_std_file : Option<String> ! none + io
refusal : &str -> u64 -> bool -> String @ shown shared, found shared, plain owned
convert : &Crate -> &[(String, Provided)] -> Converted ! mut depth + mut previous + diverge @ krate shared, std shared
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
hash vh1:1fcd55f15399f3d2eaaf936316005de58b47c451070a559b75627eaea6757836 PRELUDE
hash vh1:27ae167b297749af047cbc7b3f4d238acbaea103fc6a22a20f4856f5eec901f6 LETTERS
hash vh1:2626db096c8c31f86e93aebe13c5890300d87e305c6967f151c12ed956b29dc3 Converted
hash vh1:a353104f31380e5fccb47435a3c70f3cf6cada4fa381cdf847b9b592f113dbb4 CLOSURES
hash vh1:eb0fef78f85233172f04b912d46de00d9d312590811f71310a2257894660cc57 Own
hash vh1:aa3a4b53fbf88b3ae0b630465815421d4f188c79fdb116218d46b01bed3eaf24 Own::of
hash vh1:55ea1ea1a488205bff521118fd9a6805b273a4f52df4f0e16b54e5ceff4172ef sig_import
hash vh1:ac97bad3459a125566bb0b5f1b8899417f6f2108385570a1a0db1db50c324fc3 convert_one
hash vh1:90bbdc48e9dd67c87b820890a97c349f4b64516152d1240d8ad6e78df5cab3cb std_json_dir
hash vh1:936ef8699c0fa171aaf559ff9ba88f405c931cd8794d065a77fa738377147326 import_std
hash vh1:37dc29de6e9a7823e0916350bb284df07de91a2c10afd73ea687167c532ae860 pinned_std_file
hash vh1:cd56418059b40e40036441a80083ae5bec0126d4b0167fa01a943d25d0169af0 convert
hash vh1:0de8e39133a45dbe20ed66666b1c03179b1a68214d7686b64b586e0b7c40c7a8 visit
hash vh1:186281ac6245b6b1ba7c7badc1c11c1d4b4e726dd51ecab4afda9544a74ad830 rows_of
hash vh1:f8fc82e8c1e265aaad536b845f1694de7b9102fd1f32b2aa28ce49b9b80ac989 impl_rows
hash vh1:ec9be0676db4aecb6e227338e58ec3aede9550f2e4a3718b6eb7b5a7240d497e Method
hash vh1:eec31f10ff7d5fd7977b34c3b1d10d317f0f9bca79e922de37e201d15a842d7f Provided
hash vh1:4ec56db5715f385812cadac598a1854d4498e415323b367ef89590c0654842bb SELF_MARK
hash vh1:d3068a498995b5323f5f147b40edf41f654277e0b362df00e0378c8728ae5ded provided_in
hash vh1:7a3a66bfafb1e40c80009169cadef5efdf8514f7a982ac4a29d5f8f609b9663f filled
hash vh1:36e37ac8d3112f8bf88de2b5da9777292f06ba59ec4d5b596e76b08b946d2243 scheme_text
hash vh1:2ab02d697ea92d27f5d3f59f056e427c0f913445691ac3d1833afac57177a5c9 lettered
hash vh1:f9beeae0b76f954d40f40b11601b0a54d502ac7165a5556ad22d89f3c59c314f shifted
hash vh1:20600868cf600b384251aab750a46c613954ea78d3c5a960380baa6b947eb30e is_scheme
hash vh1:7ba7768da9964e6d7922f7800d5889febcaf2879b14e1cc3836a4c9a1ac87ca5 DEREF_MARK
hash vh1:47766c2b903c9ca4ac5ea673d01953ea2f607726fd55c8e1cf64527370c50b6f DEREF
hash vh1:0108ceaa8f34b004ea2b5a55c7d2be523f4b344e2a465aed3e10da9baae734e7 derefed
