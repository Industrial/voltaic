# voltaic interface 1.0 — generated, do not edit
edition 4.0
headers_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut end + mut i + mut j + mut named + mut start + diverge @ _path shared, text owned
nested : &[&str] -> usize -> bool @ lines shared, at shared
manual : usize -> &str -> Refusal @ at shared, reason shared
header_line : &str -> usize -> usize @ text shared, offset shared
indent_of : &str -> usize @ line shared
leading_start : &[&str] -> usize -> usize ! mut start + diverge @ lines shared, at shared
block_end : &[&str] -> usize -> usize ! mut end + mut i + diverge @ lines shared, at shared
class_name_of : &Item -> Option<String> ! none @ __vlt_a0 shared
class_at : &Item -> Option<(String, usize)> ! none @ __vlt_a0 shared
owning_data : &[Item] -> &InstanceDecl -> Option<&voltaic_ast::DataDecl> ! none @ items shared, decl shared
moved_block : &[&str] -> &InstanceDecl -> &voltaic_ast::DataDecl -> &[String] -> usize -> usize -> usize -> Result<Vec<String>, Refusal> ! fail Refusal + mut i + mut j + mut named + diverge @ lines shared, decl shared, owner shared, classes shared, start shared, at owned, end shared
header_of : &InstanceDecl -> usize -> Result<String, Refusal> ! fail Refusal + mut named @ decl shared, at shared
given_clause : &str -> usize -> Result<Vec<String>, Refusal> ! fail Refusal @ list shared, at owned
member_line_of : &str -> bool -> usize -> Result<String, Refusal> ! fail Refusal @ line shared, local shared, _at shared
rebuilt : &[&str] -> &[(usize, usize)] -> &[(usize, Vec<String>)] -> String ! mut i + diverge @ lines shared, removed shared, placed shared
HEADERS : Rewrite
hash vh1:b0ac2c573641632b7a22c332ce9899d8c1987c68acea2547ce9949ada15fb388 HEADERS
