# voltaic interface 1.0 — generated, do not edit
edition 4.0
ts_command : &[String] -> Result<(), String> ! fail String + io @ args shared
ts_summary : &voltaic_ts::Printed -> String @ result shared
parse_ts_args : &[String] -> Result<TsArgs, String> ! fail String @ args shared
ts_arg : &String -> bool -> &mut TsArgs -> Result<bool, String> ! fail String + mut parsed @ arg shared, wants_out shared, parsed unique
TsArgs.input field
TsArgs.out field
TsArgs.plain field
TsArgs.json field
hash vh1:83f8b3c5ed2783e4d18edb674e189606473be945a6089f85d74ce232e2ee5b13 ts_command
hash vh1:8a726e08885649c012102d97b74f67673a4291648039490804d81459e07606f0 ts_summary
hash vh1:cb2ec6539fadcb4e0ec99445af1a80c88917a2e98ba2dcb3ce55cc57826236dd TsArgs
hash vh1:6c7ddfb0a6c2d0e8819c68a060d7293795b3a81105062d168288c3cbfe522ca3 parse_ts_args
