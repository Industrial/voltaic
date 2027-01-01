# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
instance voltaic_driver::Artifact Skeletons
hash vh1:820a926898924f7afde5a4bc26e3a5a137883db06bf461aa875a3dfdeefd635e ExplainArgs
hash vh1:ad194e5451951d6ac4fa05fb1c9778e65db66c88cfe31621b77def6b197dd096 parse_explain_args
hash vh1:a281223eda12675cbd6cc0de636cf19b6188458d8141addc903118d4459813c3 explain_command
hash vh1:bd12def971a6fc6d625250fec40c2d9e78278ea55bf82c6fb7384d954dc420de skeleton_file
hash vh1:243a9c409ad4a4a1a613adfd06dd7659182d81d8fb4d6009b12a3f323ff55791 skeleton_path
hash vh1:bcd72b8698961aee9245154913cb458c7e990c8a8c8082054ec60a38b08ec1f6 write_skeleton
hash vh1:d01f273be3910aae03d89ca763420b3a8f48039884782de4b84ca68f1f889a78 skeleton_text
hash vh1:e212fe6325834babb99962e5091efe957ac63b1ccae39385d272557a3a8de38c Skeletons
