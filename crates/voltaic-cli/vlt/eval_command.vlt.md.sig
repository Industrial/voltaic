# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_eval_args : &[String] -> Result<EvalArgs, String> ! fail String + mut expression + mut i + mut json + diverge @ args shared
eval_command : &[String] -> Result<(), String> ! fail String + io + mut expression + mut i + mut json + diverge @ args shared
eval_json : &Session -> &str -> Result<(), String> ! fail String @ session shared, expression shared
print_answer : &str -> &Answer -> () ! io @ name shared, answer shared
EvalArgs.expression field
EvalArgs.options field
EvalArgs.json field
hash vh1:c06dd7c1a8e09a2a44ad7efa9b1e250e9a3b154e7fd517604de195dbc37f0a97 EvalArgs
hash vh1:ad5f8b2bab18d2b2871b6ae0ebdf1ddfc0c8ba1636a91c6f299b3f29bf16366c parse_eval_args
hash vh1:46068044728bc7b0cd6d0df0f9365c5fe41ea510adb889e65efe9bd9a041bafe eval_command
hash vh1:ab9a3687eb984d195a200ce589959aaa090aa421215a05d3a53a01f887f176a7 print_answer
