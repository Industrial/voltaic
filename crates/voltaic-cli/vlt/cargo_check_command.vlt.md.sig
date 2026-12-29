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
hash vh1:1d4ae4ac9e4c17da637c92e3a3b0e36a91b10a2059a553f34de1621e9c7ff7df cargo_check_command
hash vh1:bff7b96933a430046c13274be302a1d044393b28b56b11b95a4388e337138b4b compiler_message
hash vh1:beff3b0256909bb1a8aa2fa80471292cd47acfb6ac7b3f10e4d659660c8cd95e resolve_rust
hash vh1:779a9e1a8854c3a1fa5c39f5111ecdd3cdfde17e3d71bd41574214e60d2ab5c1 source_of
hash vh1:6d39350b46dab5e9439a5b27627c0a5232b2b35941adf91325f8e1896a56c5ad cargo_path
hash vh1:0e204bb72e827ec5f7636163008146060fafa599a264ff0e67a0b27720e32060 is_real_cargo
