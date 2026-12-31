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
hash vh1:ff22587a6305928a321233bcce5cc896a5a41767147224e240942dd6564083f6 provision_of
hash vh1:cbc9e1e0960b538f421d1c8f284b6f10b7c123e74bb713dbf5d5dd728e834022 provide
hash vh1:5f7b54f7b71af131e6f846737360a1e798814eb8fbbf3aba0274323a18ea75e0 migrations
hash vh1:71ebb9be41cb43c9f1bf39be1308315c0d1feacd21b67b0cd6a0d149e24df921 resolved
hash vh1:d7016ea00ab63d9e5b61074f958288305995f70d9c4c42f774e18ed9f91151c1 provided_paths
hash vh1:652d83154241f7bb32142617f700477ad6c61c2918e8b57ce50337cdcab341dc watched_by
hash vh1:37a8bc4c38898187e2a24ffca288ccc3581924d54f6467e4813db79d966e4369 module_listing
hash vh1:46d6b6c0eaebdd3b6e391dc00194da9d6de483e02044f7c2ab82b80bc02f3f58 provided_by
