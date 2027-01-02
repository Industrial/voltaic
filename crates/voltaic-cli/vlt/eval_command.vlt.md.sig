# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_eval_args : &[String] -> Result<EvalArgs, String> ! fail String + mut parsed @ args shared
eval_args_from : &[String] -> Option<String> -> &mut EvalArgs -> Result<Option<String>, String> ! fail String + mut parsed @ args shared, expression owned, parsed owned
eval_command : &[String] -> Result<(), String> ! fail String + io + mut parsed @ args shared
eval_json : &Session -> &str -> Result<(), String> ! fail String @ session shared, expression shared
print_answer : &str -> &Answer -> () ! io @ name shared, answer shared
EvalArgs.expression field
EvalArgs.options field
EvalArgs.json field
hash vh1:c06dd7c1a8e09a2a44ad7efa9b1e250e9a3b154e7fd517604de195dbc37f0a97 EvalArgs
hash vh1:32233788188d82688260245d29bfba2c844f4331505da10c7c337fa2be4d7f85 parse_eval_args
hash vh1:1dea61b5a876ff1ba609ab2888a963f54021eab810bfabbf707245b1e055c9ee eval_command
hash vh1:ab9a3687eb984d195a200ce589959aaa090aa421215a05d3a53a01f887f176a7 print_answer
