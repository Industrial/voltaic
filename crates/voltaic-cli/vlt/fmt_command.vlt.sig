# voltaic 2 signature sidecar — generated, do not edit
check_command : &[String] -> Result<(), String> ! fail String + io @ args shared
report : &CheckOutcome -> bool -> Result<(), String> ! fail String + io @ outcome shared, plain shared
fmt_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut check + mut existing_sidecars + mut json + mut plain @ args shared
format_literate : &str -> String ! mut at @ source shared
format_block : &str -> String @ code shared
parse_fmt_args : &[String] -> Result<FmtArgs, String> ! fail String + mut check + mut existing_sidecars + mut json + mut plain @ args shared
FmtArgs.inputs field
FmtArgs.check field
FmtArgs.plain field
FmtArgs.existing_sidecars field
FmtArgs.json field
