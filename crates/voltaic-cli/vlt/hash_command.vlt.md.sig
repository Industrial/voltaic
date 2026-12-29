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
hash vh1:1504b897cdf09dfe2e94155f4c6ea0291d7f16ce2d41578b917f6e5299ea86b3 parse_hash_args
hash vh1:40f809d54f19fb17a5219e1a58fe456674f02fb6edad0ad79244f0571714de0c hash_command
