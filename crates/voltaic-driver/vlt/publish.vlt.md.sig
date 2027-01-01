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
hash vh1:014ffeba08fff7b3c0da067c74ae0cbd1583b4d1fec633d3f192342068ee87e5 sidecar_text
hash vh1:e7bbbac4c2a920fd8660984a49ecf75900f3e7788c8ff21291404452e2f9f51e import_templates
hash vh1:03292aa7d11c8eb1282db36068096c7e960a2416a048608fefcb6a1ee80255d0 inject
