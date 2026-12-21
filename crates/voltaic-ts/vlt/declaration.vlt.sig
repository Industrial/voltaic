# voltaic 2 signature sidecar — generated, do not edit
data_text : &DataDecl -> &[String] -> Result<String, String> ! fail String @ decl shared, known shared
ranged : &str -> &IntRange -> Result<String, String> ! fail String @ name shared, range shared
variant : &Constructor -> &[String] -> Result<Shape, String> ! fail String @ constructor shared, known shared
payload : &ConstructorFields -> &[String] -> Result<Shape, String> ! fail String @ fields shared, known shared
positions : &[TypeExpr] -> &[String] -> Result<Shape, String> ! fail String @ types shared, known owned
record : &[FieldDecl] -> &[String] -> bool -> Result<Shape, String> ! fail String @ fields shared, known shared, wide shared
alias_text : &TypeAlias -> &[String] -> Result<String, String> ! fail String @ decl shared, known shared
const_text : &ConstDecl -> &[String] -> Result<String, String> ! fail String @ decl shared, known shared
declared : &str -> &str -> &str -> String @ name shared, ty shared, guard shared
guards : &str -> &str -> bool @ ty shared, name shared
renamed : &[Trivia] -> bool @ leading shared
plain : &str -> String @ text shared
reserved : &str -> bool @ name shared
