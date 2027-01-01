# voltaic interface 1.0 — generated, do not edit
edition 4.0
check_command : &[String] -> Result<(), String> ! fail String + io + mut i + mut par + diverge @ args shared
skip_of : &[String] -> voltaic_driver::Skip @ args shared
report : &CheckOutcome -> bool -> Result<(), String> ! fail String + io @ outcome shared, plain shared
take_hints : &[String] -> Result<(Vec<String>, bool), String> ! fail String + mut i + mut par + diverge @ args shared
fmt_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut check + mut json + mut plain + mut sidecars @ args shared
fmt_sources : &[PathBuf] -> Result<Vec<PathBuf>, String> ! fail String @ inputs shared
format_literate : &str -> String ! mut at @ source shared
format_block : &str -> String @ code shared
parse_fmt_args : &[String] -> Result<FmtArgs, String> ! fail String + mut check + mut json + mut plain + mut sidecars @ args shared
SKIP_FLAGS : &[&str]
FmtArgs.inputs field
FmtArgs.check field
FmtArgs.plain field
FmtArgs.sidecars field
FmtArgs.json field
hash vh1:76e089f8cdcce23da6e05f540ad99ea8452faa60997fbacbc29dbbbd58881303 SKIP_FLAGS
hash vh1:dec98b75c2fe6e7b15448042084381111fcce9b034e8af834b833c1f9b9d398d check_command
hash vh1:cd744ba40736153e5a54a548289338c0921a0362601d2bbc3f18d1fcddfb787b skip_of
hash vh1:bad984a64d7967d069b37b9a57ede04123e1b25594aa4504e0aa70e84ef07032 report
hash vh1:ed79b7cae5d2f8678e9df82a7c184cd6d1afcadad9388b511cc56dc5dc16b130 take_hints
hash vh1:f2e59edd17f3692ac9d394ec5aa050c9c0d117f70ef00889391a6a793926028d fmt_command
hash vh1:c813bd33e7d03f4e623683a8f8b028b8186919b770a3f9768394dc81f0435f0b format_literate
hash vh1:b16b70a4c4cbd398198321dea9b3f2584398e8ce6cf2b60a20a7ac42ec5783ee FmtArgs
hash vh1:f5bbc7396f4c4a9239e9a55444644dcbf6ceec4689cf251899e31116b474085f parse_fmt_args
