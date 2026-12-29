# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_semver_args : &[String] -> Result<SemverArgs, String> ! fail String + mut base + mut declared + mut json + diverge @ args shared
semver_command : &[String] -> Result<(), String> ! fail String + io + mut base + mut declared + mut json + mut read + diverge @ args shared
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
hash vh1:3f3d0f0bfaca09e562aa140d013bd7f7f11f0c2175fb9c6cd5edb9f65671f6ff parse_semver_args
hash vh1:70c1032134155868adb803034aa96f239342c82695d759322ca015d44965649d semver_command
hash vh1:3625fe0b2f9e7d3945f6c1f5276724740a268faba7f82f91b57f9871b58a8243 regenerated
hash vh1:14cfb6911d29198ddc093caa327c949332eeae032a3d1f39c0787cc9ead09f47 one_file
