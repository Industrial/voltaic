# voltaic 2 signature sidecar — generated, do not edit
parse_eval_args : &[String] -> Result<EvalArgs, String> ! fail String + mut expression + mut i + mut json + diverge @ args shared
eval_command : &[String] -> Result<(), String> ! fail String + io + mut expression + mut i + mut json + diverge @ args shared
eval_json : &Session -> &str -> Result<(), String> ! fail String @ session shared, expression shared
print_answer : &str -> &Answer -> () ! io @ name shared, answer shared
EvalArgs.expression field
EvalArgs.options field
EvalArgs.json field
