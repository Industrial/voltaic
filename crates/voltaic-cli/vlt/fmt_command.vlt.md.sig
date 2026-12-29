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
hash vh1:2aafee753e07ea15bbc94e350d9ce835000f65f76bfadc757331c058c9c4358a SKIP_FLAGS
hash vh1:6373c71dc62f21ba6f6478ecac2f09d0a2306a6def47dce98a1cc0a0354c25c8 check_command
hash vh1:cd744ba40736153e5a54a548289338c0921a0362601d2bbc3f18d1fcddfb787b skip_of
hash vh1:a68648cd0c2aef0dac99570f969db0f4447ad9d7f3983f32b99568730e042c2c report
hash vh1:ed79b7cae5d2f8678e9df82a7c184cd6d1afcadad9388b511cc56dc5dc16b130 take_hints
hash vh1:ab40d601642e032535f36c31634784484cfdf40a6c1ce46a1807c7e033157beb fmt_command
hash vh1:64c8619f53932e983815f6bd4346461f4b7828b9dbc9d482a023138592b67fab format_literate
hash vh1:b16b70a4c4cbd398198321dea9b3f2584398e8ce6cf2b60a20a7ac42ec5783ee FmtArgs
hash vh1:62a7863ecda04e50558ffe82c51b69a7c6b6f89c8111fa47b02966f1d967c74b parse_fmt_args
