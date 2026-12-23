# voltaic 2 signature sidecar — generated, do not edit
is_provide : &Trivia -> bool @ t shared
is_derive : &Trivia -> bool @ t shared
is_schema : &Path -> bool @ path shared
provision_of : &str -> Result<Provision, String> ! fail String + mut depth + mut quoted @ text shared
split_top : &str -> Vec<String> ! mut depth + mut quoted @ text shared
provide : &mut Program -> &Path -> Vec<Unresolved> ! io + mut ? + mut base + mut depth + mut quoted + diverge @ program shared, from shared
provide_module : &mut ModuleDecl -> &Path -> Vec<Unresolved> ! io + mut ? + mut base + mut depth + mut quoted + diverge @ m shared, from shared
schema_at : &Path -> &str -> Result<Schema, (Code, String)> ! fail (Code, String) + io @ path shared, shown owned
placed : &SchemaError -> &[(usize, String)] -> &str -> String @ e shared, marks shared, shown shared
migrations : &Path -> &str -> Result<Vec<PathBuf>, String> ! fail String + io @ dir shared, shown shared
item_name : &Item -> Option<String> ! none @ __vlt_a0 shared
refusal : &str -> Span -> Code -> String -> Unresolved @ name shared, span owned, code owned, shown owned
declarations : &Schema -> &Provision -> &[Trivia] -> Span -> &str -> Result<Vec<Item>, (Code, String)> ! fail (Code, String) + mut base + mut depth + diverge @ schema shared, asked shared, derives shared, span owned, shown shared
type_name : &str -> usize -> &str -> &[String] -> Result<String, (Code, String)> ! fail (Code, String) @ written shared, line shared, shown shared, taken shared
starts_upper : &str -> bool @ name shared
column_type : &Column -> &Schema -> &Provision -> &str -> Result<String, (Code, String)> ! fail (Code, String) + mut base + mut depth + diverge @ c shared, schema shared, asked shared, shown shared
ident : String -> Span -> Ident @ text owned, span owned
constructor : String -> ConstructorFields -> Span -> Constructor @ name owned, fields owned, span owned
data_decl : String -> Vec<Constructor> -> &[Trivia] -> Span -> DataDecl @ name owned, constructors owned, derives shared, span owned
resolved : &Path -> &str -> Result<PathBuf, String> ! fail String @ from shared, written shared
repository_of : &Path -> PathBuf @ home shared
provided_paths : &Program -> &Path -> Vec<PathBuf> ! io + mut depth + mut quoted @ program shared, from shared
provided_roots : &Program -> &Path -> Vec<PathBuf> ! mut depth + mut quoted @ program shared, from shared
watched_by : &Path -> Vec<PathBuf> ! io + mut depth + mut quoted @ source owned
module_listing : &Program -> Vec<(String, String, String)> @ program shared
data_shape : &DataDecl -> String @ d shared
fn_shape : &voltaic_ast::FnDecl -> String @ f shared
provided_by : &Path -> Vec<PathBuf> ! io + mut depth + mut quoted @ source owned
Provision.path field
Provision.mappings field
