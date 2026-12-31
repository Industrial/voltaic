# voltaic interface 1.0 — generated, do not edit
edition 4.0
published_source : &Program -> &str -> String @ program shared, source shared
published_source_with : &Program -> &str -> &[String] -> String @ program shared, source shared, extra shared
kinded_of : &[Item] -> Vec<String> @ items shared
sidecar_text : String -> &Path -> String ! io + mut climbed + mut end + mut file + mut here + mut offset + diverge @ rendered owned, input shared
read_published : &str -> (String, Vec<(String, String)>) @ text shared
published : &Item -> &[String] -> bool @ item owned, kinded owned
slice : &str -> Span -> &str @ source shared, at shared
import_templates : &Program -> &Path -> Imported ! io + mut climbed + mut end + mut file + mut here + mut offset + diverge @ program shared, from shared
inject : &mut Program -> &Path -> Vec<Unresolved> ! io + mut changed + mut climbed + mut end + mut file + mut here + mut offset + diverge @ program shared, from shared
pruned : ImportDecl -> &[String] -> Option<ImportDecl> ! none + mut changed @ decl owned, erased shared
names_in : &str -> Vec<String> @ tail shared
sibling_home : &Path -> &str -> Option<Home> ! none + io + mut file @ root shared, path shared
upstream_home : &Path -> &str -> Option<Home> ! none + io + mut file @ from shared, path shared
sibling : &Path -> &str -> Option<(PathBuf, Vec<String>)> ! none + mut file @ root shared, path shared
crate_root : &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ from shared
end_of : &Program -> usize ! mut end @ program shared
templates_of : &Program -> &[String] -> Vec<String> @ program shared, kinded shared
escapes : &Program -> &[String] -> &[String] -> Vec<(String, String)> @ program shared, kinded shared, templates shared
top_name : &Item -> Option<String> ! none @ __vlt_a0 shared
home_path : &str -> &str @ path owned
Imported.items field
Imported.erased field
Imported.refused field
Imported.text field
Home.source field
Home.program field
Home.names field
Home.escaped field
hash vh1:1f896b1613d1f69a8feed8aab45ecac918533ba0addadf9e9253057440a95609 Imported
hash vh1:3526880011f40bb42d6335783443c950a4590dfaa31c1da87599e3799da995db published_source
hash vh1:53c15f54b1864322e881284953a3c6f2861bdc90fe15377d256f575533998263 published_source_with
hash vh1:0883cc007e8696b380e49aad1e8d7e3d7f6031c0647fe8d577782dc2ef6846e8 sidecar_text
hash vh1:a337db619547e947ee17b3b5661dd4b0800999736f2279b46084f52bf9d905f5 import_templates
hash vh1:1def30d5be4573938f3aeba2166132ab7c3e247545840a6f6a891d2ce8492ecf inject
