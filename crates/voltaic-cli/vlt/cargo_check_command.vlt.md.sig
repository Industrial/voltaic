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
hash vh1:4146018fd467de37cf2e48b147af6cd661f38479e525545d812b9a0b26973450 cargo_check_command
hash vh1:04f2090e74d5f8f4329a10d838e8c4cdb19a0759aeb59005fb5520eb4c2bf653 compiler_message
hash vh1:36644632e034ad0f4319ac8274ae17174be6d8ee478e3fd14993542b47a0536c resolve_rust
hash vh1:445866f9f2cdfd4d2cb8e315f72f67a8842c964c29ef7c43512c571d511962af source_of
hash vh1:cc1d82dddefc886f706ccfbf2786f43287ab2cf63ce4362143f0fcee2a977da0 cargo_path
hash vh1:ca4f14528649db6bf0f5248686f30362584aa565c776d2626f71aac7af604f8e is_real_cargo
