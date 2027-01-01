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
hash vh1:1714264a2a323758af5dc16ccd5ce31bb9c94fd96a76b2a150018d392dd8cf86 data_text
hash vh1:e5b4ec921b47e6eb1ed021236afbaf4cdef04bbc5799a78e748cc62d134aeb04 alias_text
hash vh1:d71f903058c9c65533b49d94191d727c7cc2c70127dc401ed3ce80f4fd757b9f alias_params
hash vh1:c261ecc03dafee1c321a7bfe64f71aec8e7af57336850d60c0f59a80af0d8fdc const_text
hash vh1:bd42b4b7993c35a7b6e69a9399b2018881ecf621421cd7c24b0f42b5f7bfaecd plain
