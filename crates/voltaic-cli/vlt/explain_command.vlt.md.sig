# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_explain_args : &[String] -> Result<ExplainArgs, String> ! fail String + mut name + mut parsed @ args shared
explain_arg : &String -> Option<String> -> &mut ExplainArgs -> Result<Option<String>, String> ! fail String + mut parsed @ arg shared, name owned, parsed unique
explain_command : &[String] -> Result<(), String> ! fail String + io + mut name + mut parsed @ args shared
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
instance voltaic_driver::Artifact Skeletons
hash vh1:820a926898924f7afde5a4bc26e3a5a137883db06bf461aa875a3dfdeefd635e ExplainArgs
hash vh1:bd2c1092ab20a78c2b974edf74f1a11fceb36809de0db252df60a7ea50fe7e8c parse_explain_args
hash vh1:a2375bd39fa8b6b26c8d21c5829a01b8753ed140792229862c3cca5754418988 explain_command
hash vh1:2267a2ad6ecdf2b4a89a6752de717a011abb898a7637a71d3f454634dc0017a1 skeleton_file
hash vh1:243a9c409ad4a4a1a613adfd06dd7659182d81d8fb4d6009b12a3f323ff55791 skeleton_path
hash vh1:2c84c646e83a5823118f089984cc9957bacd74f9fc8d3618e02a05ff710f5ef1 write_skeleton
hash vh1:51494640e6792662056e75772c0b61910cac190050dc4edf1072e9e00d32f907 skeleton_text
hash vh1:e212fe6325834babb99962e5091efe957ac63b1ccae39385d272557a3a8de38c Skeletons
