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
hash vh1:4b42e993faefa4416869a86e6bc6053f718e2ce55edf5550f57f632884177917 cargo_check_command
hash vh1:f175d1677382623686cffea64fdbb4f6a6b6e639665b1f0eb750eda02c0cf668 compiler_message
hash vh1:b54388aaebdbf7a1884ea999ade6277bab8b3004897dcd1411130bbb45d5e845 resolve_rust
hash vh1:4712789931641c5a4d8ec95d2e0f48e5b89276772a58f67f285ad649cad70f40 source_of
hash vh1:9dce0f3b2374b9f8124959b1b804a2c84cad9d62fc8b4c28df33fe65549d01d3 cargo_path
hash vh1:5ebe9aad684e058c250368de7ab8363817b51b2c89ac31ab14c9f2a76de16b00 is_real_cargo
