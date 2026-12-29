# voltaic interface 1.0 — generated, do not edit
edition 4.0
ts_command : &[String] -> Result<(), String> ! fail String + io + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
ts_summary : &voltaic_ts::Printed -> String @ result shared
parse_ts_args : &[String] -> Result<TsArgs, String> ! fail String + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
TsArgs.input field
TsArgs.out field
TsArgs.plain field
TsArgs.json field
hash vh1:15e8c406489362cbe7ba84f357fe043fbb38db90aff39d4c26db9a5171bcf24b ts_command
hash vh1:8a726e08885649c012102d97b74f67673a4291648039490804d81459e07606f0 ts_summary
hash vh1:cb2ec6539fadcb4e0ec99445af1a80c88917a2e98ba2dcb3ce55cc57826236dd TsArgs
hash vh1:8b7ace180f444e7e802d620ba404f44baefe8b102cbd5b13ab7c2b1152413602 parse_ts_args
