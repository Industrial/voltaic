# voltaic interface 1.0 — generated, do not edit
edition 4.0
ts_command : &[String] -> Result<(), String> ! fail String + io + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
ts_summary : &voltaic_ts::Printed -> String @ result shared
parse_ts_args : &[String] -> Result<TsArgs, String> ! fail String + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
TsArgs.input field
TsArgs.out field
TsArgs.plain field
TsArgs.json field
hash vh1:dc4f9b3a3389a29675cd20c351d17507fe073fb5b70575212013e9e291095440 ts_command
hash vh1:8a726e08885649c012102d97b74f67673a4291648039490804d81459e07606f0 ts_summary
hash vh1:cb2ec6539fadcb4e0ec99445af1a80c88917a2e98ba2dcb3ce55cc57826236dd TsArgs
hash vh1:b1baed851560b82ea672b1c9cfceae41074ef0f11aa06f88567da8227f5923f7 parse_ts_args
