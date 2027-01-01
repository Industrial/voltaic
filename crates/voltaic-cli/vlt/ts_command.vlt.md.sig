# voltaic interface 1.0 — generated, do not edit
edition 4.0
ts_command : &[String] -> Result<(), String> ! fail String + io + mut input + mut json + mut out + mut plain + mut refused + mut wants_out @ args shared
ts_summary : &voltaic_ts::Printed -> String @ result shared
parse_ts_args : &[String] -> Result<TsArgs, String> ! fail String + mut input + mut json + mut out + mut plain + mut refused + mut wants_out @ args shared
TsArgs.input field
TsArgs.out field
TsArgs.plain field
TsArgs.json field
hash vh1:5fc197f1c76d1b13c9d64e1e361c26c8eaac4f476c9f3a1cbe977e84ff4f4518 ts_command
hash vh1:8a726e08885649c012102d97b74f67673a4291648039490804d81459e07606f0 ts_summary
hash vh1:cb2ec6539fadcb4e0ec99445af1a80c88917a2e98ba2dcb3ce55cc57826236dd TsArgs
hash vh1:05dc5a69a980097394b6024264220a1bb294e3f2ca3c06233720650adcd658ee parse_ts_args
