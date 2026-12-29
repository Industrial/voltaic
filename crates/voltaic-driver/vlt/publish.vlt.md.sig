# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:1f896b1613d1f69a8feed8aab45ecac918533ba0addadf9e9253057440a95609 Imported
hash vh1:a5bc927fa1e40b9e2983fa2c0fe61b173187b09f578e4127a231aaefe1d80a72 published_source
hash vh1:1803a9b9e50b8826c08b8d93ebe93ce3dedf1e91d28ed3d697bd5d0a1e5ee7eb sidecar_text
hash vh1:38b695addeff9f5862ad6e8f75a6d4c456caffebec3fe7b9a0ad0cd014d2ab71 import_templates
hash vh1:7920e52dab4b582463c3ad9f3f32e4ccfd3f92564bd46c0886aaf880b08aaa48 inject
