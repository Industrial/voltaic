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
hash vh1:7382991a0796b2f476a298246baa1d51460680970cfa416eddf459c38330eeeb ts_command
hash vh1:8a726e08885649c012102d97b74f67673a4291648039490804d81459e07606f0 ts_summary
hash vh1:cb2ec6539fadcb4e0ec99445af1a80c88917a2e98ba2dcb3ce55cc57826236dd TsArgs
hash vh1:75f013098fb173415834a76d490d4b37b8993a349229817f59325fd3a5407359 parse_ts_args
