# voltaic 2 signature sidecar — generated, do not edit
data_text : &DataDecl -> &Scope -> Result<String, String> ! fail String + mut found @ decl shared, scope shared
field_lines : &[FieldDecl] -> &Scope -> Result<String, String> ! fail String @ fields shared, scope shared
position_lines : &[TypeExpr] -> &Scope -> Result<String, String> ! fail String @ types shared, scope shared
ordering : &str -> &DataDecl -> String ! mut found @ name shared, decl shared
derives_any : &DataDecl -> &[&str] -> bool ! mut found @ decl shared, names shared
is_ordered : &DataDecl -> bool ! mut found @ decl shared
inductive : &str -> &DataDecl -> &Scope -> &str -> Result<String, String> ! fail String @ name shared, decl shared, scope shared, suffix shared
constructor_line : &str -> &Constructor -> &Scope -> Result<String, String> ! fail String @ owner shared, constructor shared, scope shared
derived_classes : &DataDecl -> String ! mut found @ decl shared
mentions_itself : &DataDecl -> bool ! mut found @ decl shared
alias_text : &TypeAlias -> &Scope -> Result<String, String> ! fail String @ decl shared, scope shared
const_text : &ConstDecl -> &Scope -> Result<String, String> ! fail String @ decl shared, scope shared
