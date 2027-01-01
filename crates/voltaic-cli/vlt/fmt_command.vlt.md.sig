# voltaic interface 1.0 — generated, do not edit
edition 4.0
check_command : &[String] -> Result<(), String> ! fail String + io + mut i + mut par + mut refused + diverge @ args shared
skip_of : &[String] -> voltaic_driver::Skip @ args shared
report : &CheckOutcome -> bool -> Result<(), String> ! fail String + io @ outcome shared, plain shared
take_hints : &[String] -> Result<(Vec<String>, bool), String> ! fail String + mut i + mut par + mut refused + diverge @ args shared
fmt_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut check + mut json + mut plain + mut refused + mut sidecars @ args shared
fmt_sources : &[PathBuf] -> Result<Vec<PathBuf>, String> ! fail String @ inputs shared
format_literate : &str -> String ! mut at @ source shared
format_block : &str -> String @ code shared
parse_fmt_args : &[String] -> Result<FmtArgs, String> ! fail String + mut check + mut json + mut plain + mut refused + mut sidecars @ args shared
SKIP_FLAGS : &[&str]
FmtArgs.inputs field
FmtArgs.check field
FmtArgs.plain field
FmtArgs.sidecars field
FmtArgs.json field
hash vh1:76e089f8cdcce23da6e05f540ad99ea8452faa60997fbacbc29dbbbd58881303 SKIP_FLAGS
hash vh1:632bff7884e82ce5540f5cae864dc193f0d4ec39b6e96e114cbdec7169ee428c check_command
hash vh1:cd744ba40736153e5a54a548289338c0921a0362601d2bbc3f18d1fcddfb787b skip_of
hash vh1:bad984a64d7967d069b37b9a57ede04123e1b25594aa4504e0aa70e84ef07032 report
hash vh1:132d88b670f932e14ca59d8a4458529facd049c5ddeaf8e27792ac506ac5a175 take_hints
hash vh1:14b52832240fd06d9f71eddd47df0516139d89d4add4625e9ec6f9fc01fed7d6 fmt_command
hash vh1:c813bd33e7d03f4e623683a8f8b028b8186919b770a3f9768394dc81f0435f0b format_literate
hash vh1:b16b70a4c4cbd398198321dea9b3f2584398e8ce6cf2b60a20a7ac42ec5783ee FmtArgs
hash vh1:cbe5f6c4966cca78ad7bc8ff7e9f7548579b8a65dc34011ff650a41e9e2f9430 parse_fmt_args
