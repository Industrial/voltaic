# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_eval_args : &[String] -> Result<EvalArgs, String> ! fail String + mut expression + mut i + mut json + mut refused + diverge @ args shared
eval_command : &[String] -> Result<(), String> ! fail String + io + mut expression + mut i + mut json + mut refused + diverge @ args shared
eval_json : &Session -> &str -> Result<(), String> ! fail String @ session shared, expression shared
print_answer : &str -> &Answer -> () ! io @ name shared, answer shared
EvalArgs.expression field
EvalArgs.options field
EvalArgs.json field
hash vh1:c06dd7c1a8e09a2a44ad7efa9b1e250e9a3b154e7fd517604de195dbc37f0a97 EvalArgs
hash vh1:f8a8d811937e3e29642451c41c35da7a194708f1a3462f00c4341bde0d8d22eb parse_eval_args
hash vh1:ab1f2d6f74b923245c6a893b125c35a414ecaf63b9950621f73158d1fc9f6417 eval_command
hash vh1:ab9a3687eb984d195a200ce589959aaa090aa421215a05d3a53a01f887f176a7 print_answer
