# voltaic 2 signature sidecar — generated, do not edit
published_source : &Program -> &str -> String @ program shared, source shared
published_source_with : &Program -> &str -> &[String] -> String @ program shared, source shared, extra shared
kinded_of : &[Item] -> Vec<String> @ items shared
sidecar_text : String -> &Path -> String ! io + mut climbed + mut end + mut here + mut offset + diverge @ rendered owned, input shared
read_published : &str -> (String, Vec<(String, String)>) @ text shared
published : &Item -> &[String] -> bool @ item owned, kinded owned
slice : &str -> Span -> &str @ source shared, at shared
import_templates : &Program -> &Path -> Imported ! mut climbed + mut end + mut here + mut offset + diverge @ program shared, from shared
inject : &mut Program -> &Path -> Vec<Unresolved> ! mut changed + mut climbed + mut end + mut here + mut offset + diverge @ program shared, from shared
pruned : ImportDecl -> &[String] -> Option<ImportDecl> ! none + mut changed @ decl owned, erased shared
names_in : &str -> Vec<String> @ tail shared
sibling_home : &Path -> &str -> Option<Home> ! none + io + mut file @ root shared, path shared
upstream_home : &Path -> &str -> Option<Home> ! none + io + mut file @ workspace shared, path shared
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
