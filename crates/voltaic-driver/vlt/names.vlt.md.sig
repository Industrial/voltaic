# voltaic 2 signature sidecar — generated, do not edit
resolve_names : &mut Program -> &Path -> Vec<Unresolved> ! io + mut at + mut climbed + mut here + mut inside + mut listed + mut loaded + mut outside + diverge @ program shared, from shared
enter : String -> SourceInHand @ text owned
drop : SourceInHand -> () @ it unique
resolve_names_in : &mut Program -> &Path -> &str -> Vec<Unresolved> ! io + mut at + mut climbed + mut here + mut inside + mut listed + mut loaded + mut outside + diverge @ program shared, from shared, source shared
inner_trivia : &mut Vec<Trivia> -> Vec<Trivia> @ leading shared
ambiguity : String -> Span -> Vec<(String, String)> -> Unresolved @ name shared, span owned, hits shared
import_of : &str -> Option<Item> ! none @ path shared
bare_use : &[Token] -> usize -> Option<String> ! none @ tokens shared, at shared
is_equals : &TokenKind -> bool @ __vlt_a0 shared
after_step : &TokenKind -> bool @ __vlt_a0 shared
hits_for : String -> &[(String, String, String)] -> &[(String, String, String)] -> Vec<(String, String)> @ name shared, inside shared, outside shared
std_path : &str -> Option<&str> ! none @ name shared
taken_names : &Program -> &str -> Vec<String> @ program shared, source shared
imported_names : &str -> Vec<String> @ path shared
declared_in : &str -> Vec<String> @ source shared
exported_by : &str -> bool -> Vec<String> @ text shared, reexports shared
after_visibility : &str -> &str @ line shared
declared_head : &str -> Vec<String> @ rest shared
ident_prefix : &str -> String @ word shared
crate_names : &Path -> Vec<(String, String, String)> ! io @ from shared
dependency_names : &Path -> &Path -> Vec<(String, String, String)> ! io + mut climbed + mut here + mut listed + diverge @ from shared, root shared
declared_dependencies : &Path -> Vec<String> ! io + mut climbed + mut here + mut listed + diverge @ from shared
manifest_above : &Path -> Option<PathBuf> ! none + io + mut climbed + mut here + diverge @ from shared
SourceInHand.previous field
SourceInHand.enter method
SourceInHand.drop method
