# voltaic interface 1.0 — generated, do not edit
edition 4.0
ts_command : &[String] -> Result<(), String> ! fail String + io + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
ts_summary : &voltaic_ts::Printed -> String @ result shared
parse_ts_args : &[String] -> Result<TsArgs, String> ! fail String + mut input + mut json + mut out + mut plain + mut wants_out @ args shared
TsArgs.input field
TsArgs.out field
TsArgs.plain field
TsArgs.json field
hash vh1:e979a5c60d6074bc783a3befd5fd6df0b79973aed3c913cf9c543503e5900c10 ts_command
hash vh1:8a726e08885649c012102d97b74f67673a4291648039490804d81459e07606f0 ts_summary
hash vh1:cb2ec6539fadcb4e0ec99445af1a80c88917a2e98ba2dcb3ce55cc57826236dd TsArgs
hash vh1:7057d28a5bd3a757abc605ec265f873ecada505f9fb9aee1e5abdce72bbb3d79 parse_ts_args
