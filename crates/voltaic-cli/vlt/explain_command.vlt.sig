# voltaic 2 signature sidecar — generated, do not edit
parse_explain_args : &[String] -> Result<ExplainArgs, String> ! fail String + mut all + mut json + mut name @ args shared
explain_command : &[String] -> Result<(), String> ! fail String + io + mut all + mut json + mut name @ args shared
unread_notes : &PathBuf -> Vec<String> ! io @ file shared
named : &Value -> &str -> bool @ function shared, name shared
skeleton_file : &PathBuf -> bool -> Result<Option<Value>, String> ! fail String + io @ file owned, explicit shared
skeleton_path : &Path -> PathBuf @ output shared
write_skeleton : &Path -> &voltaic_ast::Program -> &str -> &Path -> &[String] -> Result<(), String> ! fail String + io @ output shared, program shared, source shared, input shared, written shared
skeleton_text : &voltaic_ast::Program -> &str -> &Path -> &str -> &[String] -> String @ program shared, source shared, at shared, shown shared, written shared
names : Skeletons -> &voltaic_ast::Program -> Vec<String> @ it shared, program owned
artifact : Skeletons -> &voltaic_ast::Program -> &str -> &Path -> &str -> &[String] -> String @ it shared, program owned, source owned, at owned, shown owned, written owned
ExplainArgs.name field
ExplainArgs.inputs field
ExplainArgs.json field
ExplainArgs.all field
Skeletons.names method
Skeletons.artifact method
