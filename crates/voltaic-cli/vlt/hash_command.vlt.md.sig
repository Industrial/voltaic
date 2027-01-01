# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_hash_args : &[String] -> Result<HashArgs, String> ! fail String + io + mut check + mut emit + mut json + mut normalised + mut refused @ args shared
hash_command : &[String] -> Result<(), String> ! fail String + io + mut check + mut emit + mut json + mut normalised + mut refused + diverge @ args shared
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
hash vh1:b971b244091ef535a40fbefe03706ecf3ede78513369b75b187d3a9275bc2317 parse_hash_args
hash vh1:d99cf81266653a221a326ebae118d4d5aa8ec937cf695c8274400bc2bcc6847d hash_command
