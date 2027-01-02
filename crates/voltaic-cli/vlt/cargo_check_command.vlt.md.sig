# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_cargo_check_args : &[String] -> CargoCheckArgs @ args shared
cargo_check_command : &[String] -> Result<(), String> ! fail String + io + mut located @ args shared
compiler_message : &str -> &Path -> Option<Reported> ! none + io + mut located @ line shared, here owned
text_at : &Value -> &str -> Option<String> ! none @ value shared, key shared
number_at : &Value -> &str -> usize @ value shared, key owned
is_primary : &Value -> bool @ span shared
help_of : &Value -> Option<String> ! none @ message shared
resolve_rust : &str -> Option<&Path> -> &Path -> PathBuf @ file shared, manifest shared, here shared
mapped : &RustcMessage -> &Path -> &Path -> Option<Diagnostic> ! none + io @ message shared, generated shared, here shared
source_of : &str -> &Path -> &Path -> Option<PathBuf> ! none @ recorded shared, generated shared, here shared
shown : &Path -> &Path -> String @ path shared, here shared
cargo_path : Option<PathBuf> ! none + io
is_real_cargo : &Path -> bool ! io @ candidate shared
CargoCheckArgs.forwarded field
CargoCheckArgs.plain field
CargoCheckArgs.json field
Reported.0 field
Reported.Located variant 1
Reported.Loose variant 1
hash vh1:85de66b1636e4733a139eb10f458808751f39378e53cb60ec4720925bdf89e2c CargoCheckArgs
hash vh1:aaad07cdf16d38af4e6e9d05b718627b15592bc8e5fbfa1b1f8ed65f07a2d29f Reported
hash vh1:2dc32bab1939baf4fafb2c9fc5784a2dd8b2b3a0994d07470d953250cdd32458 parse_cargo_check_args
hash vh1:c4bbccdd589d39d81f29048f28909d7052b1472eac0103903b86fe440fc72dcd cargo_check_command
hash vh1:941194ce3de2e567806997cf3ea564fc9f2b9e7bc96e0abd195d44419c825f92 compiler_message
hash vh1:1a9e22e12649bed06c4c9fe86ac83f05231979aa051453d4c7ec83ebb99f61da resolve_rust
hash vh1:513c5263b92be017a9f743fd3e94d0158565d91c1edd82f91493558de6617267 source_of
hash vh1:cc1d82dddefc886f706ccfbf2786f43287ab2cf63ce4362143f0fcee2a977da0 cargo_path
hash vh1:ca4f14528649db6bf0f5248686f30362584aa565c776d2626f71aac7af604f8e is_real_cargo
