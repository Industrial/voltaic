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
hash vh1:79a411f38e4de2d84d21b2702e7328188afb11244c3893982862c73d85621016 parse_explain_args
hash vh1:ed26e1e38c655cd46c521560d103eccf9425accb0ec3f5eeaeb60b6ac6067cdf explain_command
hash vh1:bc3b7ca27ed0a670829743379fab80d03d33240982bfee6ea8f4f152edad9261 skeleton_file
hash vh1:243a9c409ad4a4a1a613adfd06dd7659182d81d8fb4d6009b12a3f323ff55791 skeleton_path
hash vh1:e8da1da10a420f4b5c05bace27a51c0755fb2841a79c1df52901bb2fec98b8cb write_skeleton
hash vh1:73637b1074f3111fb9a02fd2bbabb0fab7b5e77b1dfd22d4934bd1a02b88b3ea skeleton_text
hash vh1:e212fe6325834babb99962e5091efe957ac63b1ccae39385d272557a3a8de38c Skeletons
