# voltaic 2 signature sidecar — generated, do not edit
ts_command : &[String] -> Result<(), String> ! fail String + io + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
ts_summary : &voltaic_ts::Printed -> String @ result shared
parse_ts_args : &[String] -> Result<TsArgs, String> ! fail String + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
TsArgs.input field
TsArgs.out field
TsArgs.plain field
TsArgs.json field
