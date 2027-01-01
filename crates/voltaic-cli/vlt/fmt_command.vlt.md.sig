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
hash vh1:e3c84ba1a41fdf073dc5e9161903986f45486b895f82bd52357c3527e04dea39 check_command
hash vh1:cd744ba40736153e5a54a548289338c0921a0362601d2bbc3f18d1fcddfb787b skip_of
hash vh1:bad984a64d7967d069b37b9a57ede04123e1b25594aa4504e0aa70e84ef07032 report
hash vh1:be103f3d0d6df21b01a7f386a6d92c40fc00e709962c35871e6853ff0ab663cf take_hints
hash vh1:b09eb15cca82bd9cd8205a7d5b0c3752eec8757031c1c493d1467d53d2593880 fmt_command
hash vh1:c813bd33e7d03f4e623683a8f8b028b8186919b770a3f9768394dc81f0435f0b format_literate
hash vh1:b16b70a4c4cbd398198321dea9b3f2584398e8ce6cf2b60a20a7ac42ec5783ee FmtArgs
hash vh1:04061fff6f10c3c87bfee3a96f9eb2ada985919b9a63b7b9725351fec90a6a7b parse_fmt_args
