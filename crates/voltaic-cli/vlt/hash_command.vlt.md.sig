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
hash vh1:bcc99b2ee9e162897a04257f90874ec02e21644e3267e5fd160517beadc089ca parse_hash_args
hash vh1:fd62b2e01a1529ecaaf01ee53713676da0a38a8095c83f27be0385311e1fabf5 hash_command
