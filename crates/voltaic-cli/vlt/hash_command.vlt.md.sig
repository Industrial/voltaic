# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_hash_args : &[String] -> Result<HashArgs, String> ! fail String + io + mut check + mut emit + mut json + mut normalised @ args shared
hash_command : &[String] -> Result<(), String> ! fail String + io + mut check + mut emit + mut json + mut normalised + diverge @ args shared
gather : &PathBuf -> &mut Vec<PathBuf> -> () ! io + diverge @ input shared, found shared
emit : &[(PathBuf, Vec<DefinitionHash>)] -> Result<(), String> ! fail String + io @ found shared
check : &[(PathBuf, Vec<DefinitionHash>)] -> Result<(), String> ! fail String + io @ found shared
printed : &[(PathBuf, Vec<DefinitionHash>)] -> Result<(), String> ! fail String + io @ found shared
listing : &[(PathBuf, Vec<DefinitionHash>)] -> Result<(), String> ! fail String + io @ found shared
row : &str -> &DefinitionHash -> Value @ file shared, one shared
normalised_forms : Vec<PathBuf> -> Result<(), String> ! fail String + io @ files shared
HashArgs.inputs field
HashArgs.emit field
HashArgs.check field
HashArgs.json field
HashArgs.normalised field
hash vh1:ea47c66630b40593548ff89a7df7bd3f50e4021fbb847d994d03a9aebbc53517 HashArgs
hash vh1:886a0d36b05a8b31d07ef514f4432be068ac481edde56e6c18848f2a80a40eaa parse_hash_args
hash vh1:dd5a25cb9148a13a1808488e319b90c53ecebbc7260ab4a6170bba444d5cf346 hash_command
