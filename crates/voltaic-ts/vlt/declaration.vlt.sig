# voltaic 2 signature sidecar — generated, do not edit
data_text : &DataDecl -> &Scope -> Result<String, String> ! fail String @ decl shared, known shared
ranged : &str -> &IntRange -> Result<String, String> ! fail String @ name shared, range shared
variant : &Constructor -> &Scope -> Result<Shape, String> ! fail String @ constructor shared, known shared
payload : &ConstructorFields -> &Scope -> Result<Shape, String> ! fail String @ fields shared, known shared
positions : &[TypeExpr] -> &Scope -> Result<Shape, String> ! fail String @ types shared, known owned
record : &[FieldDecl] -> &Scope -> bool -> Result<Shape, String> ! fail String @ fields shared, known shared, wide shared
alias_text : &TypeAlias -> &Scope -> Result<String, String> ! fail String @ decl shared, known shared
alias_params : &TypeAlias -> Vec<String> @ decl shared
const_text : &ConstDecl -> &Scope -> Result<String, String> ! fail String @ decl shared, known shared
declared : &str -> &[String] -> &str -> &str -> String @ name shared, params shared, ty shared, guard shared
type_list : &[String] -> String @ params shared
taken_guard : &str -> String @ param shared
guards : &str -> &str -> bool @ ty shared, name shared
renamed : &[Trivia] -> bool @ leading shared
plain : &str -> String @ text shared
reserved : &str -> bool @ name shared
