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
hash vh1:7a9f0eb99bf2de1456a29e97351a92b76f86868592f35cf71595a36edf90db86 parse_eval_args
hash vh1:da692991a511d7bfc9c054f11dff0a4f4494cc6ca66a0ecf665d5b545e9abb10 eval_command
hash vh1:dd81c4db2b35bda525429daba9938e57bc338a81e92c3732837bf7a07b206f60 print_answer
