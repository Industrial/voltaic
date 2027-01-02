# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_hash_args : &[String] -> Result<HashArgs, String> ! fail String @ args shared
hash_arg : &String -> &mut HashArgs -> Result<(), String> ! fail String + mut parsed @ arg shared, parsed unique
hash_command : &[String] -> Result<(), String> ! fail String + io + diverge @ args shared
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
hash vh1:1749b5a01f56a26bd5c2d94ca596e26b589e9aa86b6d8b5a91b6d97a38152c33 parse_hash_args
hash vh1:34bee3f4bcd009db6c468905e88e0937b7cf171f6cc4d0a162dc2a8d12beb889 hash_command
