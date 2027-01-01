# voltaic interface 1.0 — generated, do not edit
edition 4.0
headers_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut end + mut i + mut j + mut named + mut start + diverge @ _path shared, text owned
nested : &[&str] -> usize -> bool @ lines shared, at shared
worded : &[&str] -> usize -> bool @ lines shared, at shared
top_level : &[Item] -> &InstanceDecl -> bool @ items shared, decl shared
kinded_named : &Item -> &str -> bool @ __vlt_a0 shared, name shared
foreign_refusal : &InstanceDecl -> usize -> Option<Refusal> ! none @ decl shared, at owned
manual : usize -> &str -> Refusal @ at shared, reason shared
header_line : &str -> usize -> usize @ text shared, offset shared
indent_of : &str -> usize @ line shared
leading_start : &[&str] -> usize -> usize ! mut start + diverge @ lines shared, at shared
block_end : &[&str] -> usize -> usize ! mut end + mut i + diverge @ lines shared, at shared
class_name_of : &Item -> Option<String> ! none @ __vlt_a0 shared
class_at : &Item -> Option<(String, usize)> ! none @ __vlt_a0 shared
owning_data : &[Item] -> &InstanceDecl -> Option<&voltaic_ast::DataDecl> ! none @ items shared, decl shared
moved_block : &[&str] -> &InstanceDecl -> &voltaic_ast::DataDecl -> &[String] -> usize -> usize -> usize -> Result<Vec<String>, Refusal> ! fail Refusal + mut i + mut j + mut named + diverge @ lines shared, decl shared, owner shared, classes shared, start shared, at owned, end shared
header_of : &InstanceDecl -> usize -> Result<String, Refusal> ! fail Refusal + mut named @ decl shared, at owned
bounded : &InstanceDecl -> bool @ decl shared
given_clause : &str -> usize -> Result<Vec<String>, Refusal> ! fail Refusal @ list shared, at shared
member_line_of : &str -> bool -> usize -> Result<String, Refusal> ! fail Refusal @ line shared, local shared, _at shared
rebuilt : &[&str] -> &[(usize, usize)] -> &[(usize, Vec<String>)] -> &[usize] -> String ! mut i + diverge @ lines shared, removed shared, placed shared, respelled shared
HEADERS : Rewrite
hash vh1:92e35a1c96f2677a01179d2a0606491df49bd06d3ab6534f5a167a20a3d6d7af HEADERS
