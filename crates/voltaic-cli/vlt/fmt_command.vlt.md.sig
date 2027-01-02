# voltaic interface 1.0 — generated, do not edit
edition 4.0
check_command : &[String] -> Result<(), String> ! fail String + io @ args shared
skip_of : &[String] -> voltaic_driver::Skip @ args shared
report : &CheckOutcome -> bool -> Result<(), String> ! fail String + io @ outcome shared, plain shared
take_hints : &[String] -> Result<(Vec<String>, bool), String> ! fail String @ args shared
hints_from : &[String] -> bool -> &mut Vec<String> -> Result<bool, String> ! fail String @ args shared, par owned, kept owned
fmt_command : &[String] -> Result<(), String> ! fail String + io @ args shared
fmt_one : &PathBuf -> &FmtArgs -> &mut Vec<voltaic_diag::Diagnostic> -> &mut Vec<String> -> Result<(), String> ! fail String + io + mut at @ path shared, parsed shared, stale shared, unformatted shared
fmt_sources : &[PathBuf] -> Result<Vec<PathBuf>, String> ! fail String @ inputs shared
format_literate : &str -> String ! mut at @ source shared
format_block : &str -> String @ code shared
parse_fmt_args : &[String] -> Result<FmtArgs, String> ! fail String @ args shared
fmt_arg : &String -> &mut FmtArgs -> Result<(), String> ! fail String + mut parsed @ arg shared, parsed unique
SKIP_FLAGS : &[&str]
FmtArgs.inputs field
FmtArgs.check field
FmtArgs.plain field
FmtArgs.sidecars field
FmtArgs.json field
hash vh1:76e089f8cdcce23da6e05f540ad99ea8452faa60997fbacbc29dbbbd58881303 SKIP_FLAGS
hash vh1:582d45c78ba6c2b9c10b715da2c7824359c69bcfa26a1495c0fdad8c101af307 check_command
hash vh1:cd744ba40736153e5a54a548289338c0921a0362601d2bbc3f18d1fcddfb787b skip_of
hash vh1:bad984a64d7967d069b37b9a57ede04123e1b25594aa4504e0aa70e84ef07032 report
hash vh1:34583bb7a5106e0100daca9029c984f1cc73dcbde6c8c4cc2af18440ed9fa363 take_hints
hash vh1:03c4b25b9e865ed0c61154779b44112096d149ba122f759762a363acd8eeb6bc fmt_command
hash vh1:c813bd33e7d03f4e623683a8f8b028b8186919b770a3f9768394dc81f0435f0b format_literate
hash vh1:b16b70a4c4cbd398198321dea9b3f2584398e8ce6cf2b60a20a7ac42ec5783ee FmtArgs
hash vh1:89b2ee46afe296b0197936823c9928f44238c76cdb2f89eb62415a054a4be2ab parse_fmt_args
