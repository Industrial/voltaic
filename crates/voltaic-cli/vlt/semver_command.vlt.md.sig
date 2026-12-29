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
hash vh1:72d525bb129689fe78a7fb3987b9073c90c94092360cb60c77bdba03372a7d24 parse_semver_args
hash vh1:a8171ddeec31655b2b8c137ce2a0279ee3fc7aaab6a541531317e30ae258aa21 semver_command
hash vh1:1ce76e1a5fec9602ff2f225158da07d16ad82e6d87c0f6f74851515cb5a5ff5e regenerated
hash vh1:90386ba0f7b45ec377ab184b601b2e5b4e6142091611daf4405febb067941b66 one_file
