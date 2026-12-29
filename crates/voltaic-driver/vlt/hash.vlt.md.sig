# voltaic interface 1.0 — generated, do not edit
edition 4.0
hash_file : &Path -> Result<Vec<DefinitionHash>, String> ! fail String + io + mut at + mut bytes + mut done + mut end + mut holder + mut nth + mut start + diverge @ path shared
hash_files : &[PathBuf] -> Result<Vec<(PathBuf, Vec<DefinitionHash>)>, String> ! fail String + io + mut at + mut bytes + mut done + mut end + mut holder + mut nth + mut start + diverge @ paths shared
units_of : &[PathBuf] -> Result<Vec<Unit>, String> ! fail String + io + mut at + mut bytes + mut end + mut holder + mut nth + mut start + diverge @ members shared
hash_source : &Path -> &str -> Result<Vec<DefinitionHash>, String> ! fail String + mut at + mut bytes + mut done + mut end + mut holder + mut nth + mut start + diverge @ path owned, text shared
hash_sidecar_path : &Path -> PathBuf @ input shared
hash_sidecar_text : &[DefinitionHash] -> String @ hashes shared
escaped : &str -> String @ name shared
remembered : &Path -> &str -> Result<Vec<Normalised>, String> ! fail String + mut at + mut bytes + mut end + mut holder + mut nth + mut start + diverge @ member shared, text shared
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
published_names : &Program -> Vec<String> ! mut holder @ program shared
visible_elsewhere : &Item -> bool @ __vlt_a0 shared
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
hash vh1:f22f85ef14bc0905b1c5fccebccc7ae52fec910de6c1d7d3233cbd58198d0220 HASH_TAG
hash vh1:40e7e6e910190727b9fe3f19a01dca4842080eff93796dbdaa69e30b74e5c191 DefinitionHash
hash vh1:8201e1ddc66d69266036b0771dae90f1000b0f9bc850a7180e134af10b1ca494 Normalised
hash vh1:dd1e46164c543e0cf68514159d9d22d3df1d571dcde36314cfcd398a6ee3a429 hash_file
hash vh1:67d642acacc915d087ab24e01358cebd463ed7d07a25e31e346ec4dc27b94703 hash_files
hash vh1:4274a8c91d62a20763213e4d65c2f223b8cde7c17428f51409ef8dfcf3bee31a hash_source
hash vh1:37c9da45a7c430b2d2afe791d872ffaf941a54f9c0b29bd5e8c41f1c73bacd64 hash_sidecar_path
hash vh1:3ae03c9983670082a119070cd7cf57cc0c113a6b40ca60db8dadaf47b406f51f hash_sidecar_text
hash vh1:6b96a687f141216a6d15a04427e61d35fb655e54ebd6af3659ab44d79364cd01 normalise
hash vh1:b808c8b50db349ef4b63d404b1cc13975c7adb77e4d7f685e3c97c5a333aaf57 normalise_at
hash vh1:ab0e61e059635c75b79fd4b023dc8a4f5fda8cefc909d497edd9ccaa20228c42 hash_program
hash vh1:bdb1c97f9dae71bba8d1d81c3d10d910d2290308f08a7a10ab77d3709a1f4f90 definition_spans
hash vh1:4948aed0b53d05b1dfb32e66baf9e1020d42fc456a82fcdd19cae2661118ca65 published_names
hash vh1:1236c8d78856996d069c52d7b19a7583c3d3e86838e21cc940ca3e7b3088d62b item_text
