# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_semver_args : &[String] -> Result<SemverArgs, String> ! fail String + mut bad + mut base + mut declared + mut json + diverge @ args shared
semver_command : &[String] -> Result<(), String> ! fail String + io + mut bad + mut base + mut declared + mut json + mut read + diverge @ args shared
printed : &[Finding] -> Bump -> Option<Bump> -> () ! io @ found shared, answer_of shared, declared shared
document : &[Finding] -> Bump -> Option<Bump> -> Value @ found shared, answer_of shared, declared shared
change_json : &Finding -> Value @ one shared
regenerated_sides : &str -> &Path -> Result<(Vec<(String, Interface)>, Vec<(String, Interface)>), String> ! fail String + mut read @ revision shared, dir shared
regenerated : &Path -> Result<Vec<(String, Interface)>, String> ! fail String + mut read @ dir shared
one_file : &PathBuf -> &PathBuf -> Result<(), String> ! fail String + io @ input shared, older shared
SemverArgs.inputs field
SemverArgs.base field
SemverArgs.declared field
SemverArgs.json field
hash vh1:4469f08fdce361bb465d324f1ed456e9afe8ed585fd6d6efddaf7b0c13e80704 SemverArgs
hash vh1:128f21d1257ad2f09c5b42d3914514d85ce2353d11a514e9a8bcae96e56c0ffd parse_semver_args
hash vh1:eb6204276a93383a1effd1d2255bcf81bebafac0719b7f8d5ebd9fbcb73ac00b semver_command
hash vh1:2a304e74c28a3f8dbf3ad9c8dab2ad61ea8fbf6fa8e7599e3194684f402bff81 regenerated
hash vh1:b3a980068a24187e449637f131b2697135a91f372bc54c1520d1ea074e66f0d0 one_file
