# voltaic 2 signature sidecar — generated, do not edit
parse_eval_args : &[String] -> Result<EvalArgs, String> ! fail String + mut expression + mut i + diverge @ args shared
eval_command : &[String] -> Result<(), String> ! fail String + io + mut expression + mut i + diverge @ args shared
print_answer : &str -> &Answer -> () ! io @ name shared, answer shared
EvalArgs.expression field
EvalArgs.options field
