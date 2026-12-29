# voltaic interface 1.0 — generated, do not edit
edition 4.0
ts_command : &[String] -> Result<(), String> ! fail String + io + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
ts_summary : &voltaic_ts::Printed -> String @ result shared
parse_ts_args : &[String] -> Result<TsArgs, String> ! fail String + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
TsArgs.input field
TsArgs.out field
TsArgs.plain field
TsArgs.json field
hash vh1:0289b305c923d023e9094550ba9b630129cd6f883415264d15f38e7e1c3ec687 ts_command
hash vh1:848f68a10bd505ae78e5ba56747fd3952f9379056aa0dc9cfae91adc932ecf9e ts_summary
hash vh1:cb2ec6539fadcb4e0ec99445af1a80c88917a2e98ba2dcb3ce55cc57826236dd TsArgs
hash vh1:505bb8f7880d714c75a882c63df3402e4df48b53fb32ddce328886fefa1f68a9 parse_ts_args
