# voltaic interface 1.0 — generated, do not edit
edition 4.0
resolve_names : &mut Program -> &Path -> Vec<Unresolved> ! io + mut at + mut climbed + mut here + mut inside + mut listed + mut loaded + mut outside + diverge @ program shared, from shared
drop : SourceInHand -> () @ it unique
enter : String -> SourceInHand @ text owned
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
SourceInHand.drop method
SourceInHand.enter method
instance Drop SourceInHand
hash vh1:580209c71bbf192513664067f399e29ba82ccdd0087f604257fc035e3d4c7d03 resolve_names
hash vh1:4870fb25e66a54ea18a33b4a147e7161c3a4121e0f09e4c993446f83739ac3b2 SourceInHand
hash vh1:fc8a0c44096be663290467fed1fcd6cefe30326c32ed3f6ac71c96b4fa4df8fe SourceInHand::enter
hash vh1:de96bd811b1bca6bc563425c34620ee5058d7a7163fd5004cbe16b27317bb7f9 resolve_names_in
hash vh1:719c82e71d413ee958bbe3b624008f7b54c553b2c174feff8b5ceb2fa90192fc std_path
