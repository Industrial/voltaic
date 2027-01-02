# voltaic 2 signature sidecar — generated, do not edit
out_dir : PathBuf ! io + panic
compile_dirs_in : &Path -> &[(&str, &str)] -> Result<Compiled, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ out shared, dirs shared
compile_dirs : &[(&str, &str)] -> Compiled ! io + panic @ dirs shared
write_include_macro : &Path -> () ! panic @ out shared
listed : &str -> &str -> &str -> Option<(&str, &str)> -> PathBuf ! io + panic @ source shared, into shared, prefix shared, each shared
module_names : &Path -> Vec<String> @ source shared
listing : &[String] -> &Path -> &str -> Option<(&str, &str)> -> String @ names shared, dir shared, prefix shared, each shared
module_name : &str -> &str -> String @ prefix shared, name shared
git_rev : &str -> Option<String> ! none + io @ variable shared
revision : &str -> Option<String> ! none + io @ variable shared
watch : &Path -> &[&str] -> () ! io @ dir shared, args shared
same_path : &Path -> &Path -> bool @ a shared, b shared
git : &Path -> &[&str] -> Option<String> ! none + io @ dir shared, args shared
fresh : &str -> Scratch ! io + panic @ tag shared
file : Scratch -> &str -> &str -> () ! io + panic @ it shared, name shared, text shared
drop : Scratch -> () ! io @ it unique
INCLUDE_MACRO : &str
Scratch.0 field
Scratch.fresh method
Scratch.file method
Scratch.drop method
