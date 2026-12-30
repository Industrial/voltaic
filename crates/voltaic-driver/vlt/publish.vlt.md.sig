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
hash vh1:66c1a405c3cf48f5f89baf8ba7087c7c17f1d594498e41c0671db840c7b5907b published_source
hash vh1:12b3f71a5553a79f7fbae0beeacbb287c0227876e6463575427739b3d112537b published_source_with
hash vh1:9ea13481918b8e6d209abddedc203593c2300b4feee4d33f827814f47fed7683 sidecar_text
hash vh1:e65518db83d168702f0e8cbd9fb464416b8672eb5dd2a0ffac12ae04ba6b6d6e import_templates
hash vh1:199683dd1704eb3cd27fc556aa9b6ae01cf65ac9c6f27b1b68fa30c39be32336 inject
