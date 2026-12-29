# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:05baead9c2e16538c2e2b5c0ae2f56daa02111e5afd3786294adf4e4e824a0b0 data_text
hash vh1:7bdc06106e2e65c4411128f2b1c909b20bf7a7c3945d7334dbf76423a32be6e1 alias_text
hash vh1:d71f903058c9c65533b49d94191d727c7cc2c70127dc401ed3ce80f4fd757b9f alias_params
hash vh1:f3832fc6a177d0c3e2a81dae0f0b4606166c6f0d026cd042ac155543b5bd9f1d const_text
hash vh1:bd42b4b7993c35a7b6e69a9399b2018881ecf621421cd7c24b0f42b5f7bfaecd plain
