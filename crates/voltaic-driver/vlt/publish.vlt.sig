# voltaic 2 signature sidecar — generated, do not edit
published_source : &Program -> &str -> String @ program shared, source shared
sidecar_text : String -> &Path -> String @ rendered owned, input shared
published : &Item -> &[String] -> bool @ item owned, kinded owned
slice : &str -> Span -> &str @ source shared, at shared
import_templates : &Program -> &Path -> Imported @ program shared, from shared
inject : &mut Program -> &Path -> Vec<Unresolved> @ program shared, from shared
pruned : ImportDecl -> &[String] -> Option<ImportDecl> ! none + mut changed @ decl owned, erased shared
names_in : &str -> Vec<String> @ tail shared
sibling : &Path -> &str -> Option<(PathBuf, Vec<String>)> ! none @ root shared, path shared
crate_root : &Path -> Option<PathBuf> ! none @ from shared
end_of : &Program -> usize @ program shared
templates_of : &Program -> &[String] -> Vec<String> @ program shared, kinded shared
escapes : &Program -> &[String] -> &[String] -> Vec<(String, String)> @ program shared, kinded shared, templates shared
top_name : &Item -> Option<String> ! none @ item shared
home_path : &str -> &str @ path owned
Imported.items field
Imported.erased field
Imported.refused field
Imported.text field
