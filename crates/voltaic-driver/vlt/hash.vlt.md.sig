# voltaic 2 signature sidecar — generated, do not edit
hash_file : &Path -> Result<Vec<DefinitionHash>, String> ! fail String + io + mut at + mut bytes + mut done + mut end + mut holder + mut nth + mut start + diverge @ path shared
hash_files : &[PathBuf] -> Result<Vec<(PathBuf, Vec<DefinitionHash>)>, String> ! fail String + io + mut at + mut bytes + mut done + mut end + mut holder + mut nth + mut start + diverge @ paths shared
units_of : &[PathBuf] -> Result<Vec<Unit>, String> ! fail String + io + mut at + mut bytes + mut end + mut holder + mut nth + mut start + diverge @ members shared
hash_source : &Path -> &str -> Result<Vec<DefinitionHash>, String> ! fail String + mut at + mut bytes + mut done + mut end + mut holder + mut nth + mut start + diverge @ path owned, text shared
hash_sidecar_path : &Path -> PathBuf @ input shared
hash_sidecar_text : &[DefinitionHash] -> String @ hashes shared
escaped : &str -> String @ name shared
same_file : &Path -> &Path -> bool @ left shared, right shared
unit_of : &Path -> Vec<PathBuf> ! io @ path shared
module_of : &Path -> String @ path shared
normalise : &str -> Result<Vec<Normalised>, String> ! fail String + mut at + mut bytes + mut end + mut holder + mut nth + mut start + diverge @ text owned
normalise_at : &Path -> &str -> Result<Vec<Normalised>, String> ! fail String + mut at + mut bytes + mut end + mut holder + mut nth + mut start + diverge @ path shared, text shared
hash_program : &Program -> Vec<DefinitionHash> ! mut at + mut done + mut end + mut holder + mut nth + mut start + diverge @ program owned
definitions_of : &Program -> Vec<Normalised> ! mut at + mut end + mut holder + mut nth + mut start + diverge @ program shared
definition_spans : &str -> Result<Vec<(String, Span)>, String> ! fail String + mut holder + mut nth + diverge @ text shared
unique_among : &[String] -> String -> String ! mut nth + diverge @ taken shared, name owned
unique_name : &[Normalised] -> String -> String ! mut nth + diverge @ taken shared, name owned
holder_of : &Item -> Option<String> ! none @ __vlt_a0 shared
definition_name : &Item -> Option<&str> -> Option<String> ! none @ item shared, holder shared
owned : &Option<Ident> -> &str -> String @ __vlt_a0 shared, name shared
member_name : &Item -> Option<String> ! none @ item shared
walk_item : &mut Scope -> &mut Item -> () @ scope shared, item shared
walk_members : &mut Scope -> &mut [ClassMember] -> () @ scope shared, members shared
imported : &[Item] -> BTreeMap<String, String> @ items shared
import_names : &ImportDecl -> &mut BTreeMap<String, String> -> () @ decl shared, found shared
blank_comments : &str -> String ! mut at + mut bytes + diverge @ source shared
is_comment : &TriviaKind -> bool @ __vlt_a0 shared
blank : &mut [u8] -> Span -> () ! mut at + mut bytes + diverge @ bytes unique, span shared
rendered : &str -> String ! mut at + mut end + mut start + diverge @ shown shared
without_defaults : &str -> String ! mut at + diverge @ shown shared
default_field : &[char] -> usize -> Option<usize> ! none + mut at + diverge @ chars shared, start shared
without_blank_trivia : &str -> String ! mut at + mut end + mut start + diverge @ shown shared
scrubbed : &str -> String ! mut at + diverge @ shown shared
quoted : &[char] -> usize -> char -> &mut String -> usize ! mut at + diverge @ chars shared, start shared, close shared, out shared
span_at : &[char] -> usize -> Option<usize> ! none + mut at + diverge @ chars shared, start shared
digits : &[char] -> usize -> usize ! mut at + diverge @ chars shared, start shared
hashed : &[Unit] -> Vec<Vec<DefinitionHash>> ! mut done + diverge @ units shared
definition_at : &[Unit] -> (usize, usize) -> &Normalised @ units shared, node shared
index_of : &[Unit] -> &[(usize, usize)] -> Index @ units shared, nodes shared
edges_of : &[Unit] -> &Index -> (usize, usize) -> Vec<usize> @ units shared, index shared, node shared
reachable : &[Vec<usize>] -> usize -> Vec<bool> ! mut seen + diverge @ edges shared, start shared
hash_of : &[Unit] -> &[(usize, usize)] -> &[Vec<usize>] -> &[Vec<bool>] -> &mut Vec<Option<String>> -> usize -> String ! mut done + diverge @ units shared, nodes shared, edges shared, reach shared, done unique, at shared
field : &mut blake3::Hasher -> &str -> () @ hasher shared, text shared
item_text : &Item -> String ! mut at + mut end + mut start + diverge @ item shared
HASH_TAG : &str
DefinitionHash.name field
DefinitionHash.hash field
Normalised.name field
Normalised.text field
Normalised.refers field
Normalised.methods field
Normalised.short field
Unit.home field
Unit.definitions field
Index.local field
Index.qualified field
Index.members field
