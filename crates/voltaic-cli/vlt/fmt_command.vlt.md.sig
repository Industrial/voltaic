# voltaic interface 1.0 — generated, do not edit
edition 4.0
check_command : &[String] -> Result<(), String> ! fail String + io @ args shared
skip_of : &[String] -> voltaic_driver::Skip @ args shared
report : &CheckOutcome -> bool -> Result<(), String> ! fail String + io @ outcome shared, plain shared
fmt_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut check + mut json + mut plain + mut sidecars @ args shared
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
hash vh1:2229725c695720d91dafd1b7d3fae7d4049524705061284cd4cb0d951ca4d92f check_command
hash vh1:bdbd217010feee8d3d3bd97a3ebb41e6feb35faccc5523de198c38f9eadb907d skip_of
hash vh1:e43b13ce5c2cba15df197d8a75348a9aa56f36e208a97b098e950743b5d1230a report
hash vh1:b7192dedaae8d14ec93697c81bf82987f92b5e175b61fe48218a18d77a543424 fmt_command
hash vh1:4b9363ef6f14caf6140817d378ee9aeaece89f8813e2168200c8bb77f5681163 format_literate
hash vh1:b16b70a4c4cbd398198321dea9b3f2584398e8ce6cf2b60a20a7ac42ec5783ee FmtArgs
hash vh1:f383bfe885beb9caf966cd67a12c3f3ff15487f7acec75dd216c5f64c33ed951 parse_fmt_args
