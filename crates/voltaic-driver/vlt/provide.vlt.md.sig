# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:f4c158f6617df17aa7bdd381d83878d8ca98917f5d7b2748ae6411b219c654c7 Provision
hash vh1:d7505329e55ac24558f3f8ec10bac3ee0d4720c124fa4784a19bb434081976cd is_provide
hash vh1:3f6a350d7f80644144d062f7b8470be4d6153fe62acf1bbfe2f0a2bed443fa05 is_schema
hash vh1:d8bf17845733437b5a0b5da6d8c7e07147caa239735edb82d401b59e5eb28a2c provision_of
hash vh1:46d23433028736a83f5c3244e2085c08bb7375e256c5e1956695034e1d8509bf provide
hash vh1:f585cbbf3ca6ce1bcb835842dc5786426b4a225fbe106cc3147b0598ab16b41f migrations
hash vh1:f7399981ee2fcf990c4f30380f08d887678585c40106efe6c27e2343315fde74 resolved
hash vh1:59ccc89e8caa99d0d4d1293b2014378763f8651f7520cbb20fb3f1e521856486 provided_paths
hash vh1:7b00c1061387942c5a2f90c423b040e5a09305330c166373f9c6d497e82b07b3 watched_by
hash vh1:94b50f93fb929d96548a35e978e5aa9e331930222c43b5789d8299cfa4080c9c module_listing
hash vh1:db8cc0c51c6d85fa9d5c2aa9df6757b982ecb64ca5335b86eccaf438a2150adb provided_by
