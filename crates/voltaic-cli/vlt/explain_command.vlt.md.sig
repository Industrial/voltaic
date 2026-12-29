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
hash vh1:e5f4b88ab81f52cb0b96238fc198560ada294b775541ab6d89836fb74b1347cb parse_explain_args
hash vh1:1a37f262da2d6713a367a1ea96d23dcd99ff4754bd5e2a000b310cfb8d2364b4 explain_command
hash vh1:4cd25c605bffbaa86b402967ddc0b5eca563e1f0dcf3a4e657c695c36e96dbbf skeleton_file
hash vh1:243a9c409ad4a4a1a613adfd06dd7659182d81d8fb4d6009b12a3f323ff55791 skeleton_path
hash vh1:0928ae46e953fd10cd1cd4972ad077e6c85b34f6daac41e4f0bd43a5a6020653 write_skeleton
hash vh1:af475c5c1d3b75ec0b41b943b44a239b8bd137262c0b729df262deb3f4ff5ee5 skeleton_text
hash vh1:e212fe6325834babb99962e5091efe957ac63b1ccae39385d272557a3a8de38c Skeletons
