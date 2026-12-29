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
hash vh1:f5b09090a13e4d67e372bf34ee2673c9f6889a551c4083383dcd9a8df6c1348a Own::of
hash vh1:bccbb80ad1ddacb1db62c6aa1dab4801d90a80023524423db0bf2cffb66306b5 sig_import
hash vh1:8943e3a21fe31683d0f97af88b317d7fcab6037cd0b5db09c209f618c78017b7 convert_one
hash vh1:0feb9c0924e2e586066483620f494cbccb91dda53e094a86dfc4e17abbf67d27 std_json_dir
hash vh1:d79210ecf1f6e6e9e903de4ed139ed66e2da544d22fa8a79937db4f5d9b5869f import_std
hash vh1:6384cf8f03022965ad68c65958e75ebe87ea67961848dac872253ffe0e73f4e1 pinned_std_file
hash vh1:cff9d32b396ea3ac9044f837b788aadfb0dffb6c8f23b428c1a15f731d78e8c1 convert
hash vh1:2463b6594c153834d2fc44b423c28bc0eac9e2d56b1941569073962a79cc001d visit
hash vh1:16778a7048b2839604a5450797b375ac6aa23be8e1dd03cd87c1e691169fae8d rows_of
hash vh1:9a8c1628dbbe44200f14b16296d1ab2e220ffff3975c7af90b1f68316a562c7c impl_rows
hash vh1:ec9be0676db4aecb6e227338e58ec3aede9550f2e4a3718b6eb7b5a7240d497e Method
hash vh1:eec31f10ff7d5fd7977b34c3b1d10d317f0f9bca79e922de37e201d15a842d7f Provided
hash vh1:b6428a4058dc1d1aa75f794c9f6d956cdedd78207a698ee3d67b78748ecf001c SELF_MARK
hash vh1:437932b0575eb3041bb4d15bf98e12b47dc00e6f901c43764de80b891da3cdf9 provided_in
hash vh1:95e3e700a9bdd445a960e37dbcbe99636e64cfcc0e15de54d0fc452291ba744f filled
hash vh1:e7c4ac00fb53676a571536782321c56aa4d94729c2472a5bdcfed8c0c7caa127 scheme_text
hash vh1:af2c85793b6ab175d920cf1be535902e9b82681a01a0e2ae905aacab0acc9300 lettered
hash vh1:ef3fd5fc1e051ff8bef6b6f42251e9c2ca0703a245c86e6b8251004acb7bf988 shifted
hash vh1:d32c43fb8ccf83135507924bcde00043183706ee1ba78d950f33c6cd4e70340a is_scheme
hash vh1:91d9455bb4a960ab2326300aa39031a789d350e25749d567b7b84066ab8ea0cb DEREF_MARK
hash vh1:a4b2c17627658fb43a51d01bd19481934fb59686db4869acafd5ad96dc4a98b2 DEREF
hash vh1:5a7b065400eb2eae157c95c88ebd4585a40f1416a7a974d3140e1be37d80bbd9 derefed
