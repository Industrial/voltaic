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
hash vh1:478289bb49e53580d5e038d6963dd324397b49944a2be6fe45cca8cc970e0253 data_text
hash vh1:bff77ef837e52b6029bb5727ecaaf3045973ba2b5a8ce5900d30b08b5799a10b alias_text
hash vh1:d71f903058c9c65533b49d94191d727c7cc2c70127dc401ed3ce80f4fd757b9f alias_params
hash vh1:c61e02d0df6dbf3d4661ad5b424fb08574c0c8ee320941c490af4c28b1937ccc const_text
hash vh1:bd42b4b7993c35a7b6e69a9399b2018881ecf621421cd7c24b0f42b5f7bfaecd plain
