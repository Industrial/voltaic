# voltaic 2 signature sidecar — generated, do not edit
published_source : &Program -> &str -> String @ program shared, source shared
sidecar_text : String -> &Path -> String ! io @ rendered owned, input shared
published : &Item -> &[String] -> bool @ item owned, kinded owned
slice : &str -> Span -> &str @ source shared, at shared
import_templates : &Program -> &Path -> Imported ! io + mut climbed + mut end + mut file + mut here + mut offset @ program shared, from shared
inject : &mut Program -> &Path -> Vec<Unresolved> ! io + mut changed + mut climbed + mut end + mut file + mut here + mut offset @ program shared, from shared
pruned : ImportDecl -> &[String] -> Option<ImportDecl> ! none + mut changed @ decl owned, erased shared
names_in : &str -> Vec<String> @ tail shared
sibling : &Path -> &str -> Option<(PathBuf, Vec<String>)> ! none + mut file @ root shared, path shared
crate_root : &Path -> Option<PathBuf> ! none + mut climbed + mut here @ from shared
end_of : &Program -> usize ! mut end @ program shared
templates_of : &Program -> &[String] -> Vec<String> @ program shared, kinded shared
escapes : &Program -> &[String] -> &[String] -> Vec<(String, String)> @ program shared, kinded shared, templates shared
top_name : &Item -> Option<String> ! none @ __vlt_a0 shared
home_path : &str -> &str @ path owned
Imported.items field
Imported.erased field
Imported.refused field
Imported.text field
