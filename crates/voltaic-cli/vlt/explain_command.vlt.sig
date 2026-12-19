# voltaic 2 signature sidecar — generated, do not edit
parse_explain_args : &[String] -> Result<ExplainArgs, String> ! fail String + mut all + mut json + mut name @ args shared
explain_command : &[String] -> Result<(), String> ! fail String + io + mut all + mut json + mut name @ args shared
named : &Value -> &str -> bool @ function shared, name shared
skeleton_file : &PathBuf -> bool -> Result<Option<Value>, String> ! fail String + io @ file owned, explicit shared
skeleton_path : &Path -> PathBuf @ output shared
write_skeleton : &Path -> &voltaic_ast::Program -> &str -> &Path -> &[String] -> Result<(), String> ! fail String + io @ output shared, program shared, source shared, input shared, written shared
ExplainArgs.name field
ExplainArgs.inputs field
ExplainArgs.json field
ExplainArgs.all field
