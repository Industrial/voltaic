# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_module_path : &str -> bool @ place shared
located_name : &str -> Result<Located, String> ! fail String + mut found @ place shared
crate_root : PathBuf
module_file : &Path -> &[String] -> Option<PathBuf> ! none + mut found @ root shared, segments shared
module_of : &Path -> &Path -> Option<Vec<String>> ! none @ root shared, file shared
bare : &str -> Option<String> ! none @ shown shared
module_text : &[String] -> String @ segments shared
import_of : &str -> Option<Import> ! none @ line shared
entry_name : &str -> &str @ entry owned
entry_local : &str -> &str @ entry owned
names_from : &str -> &str -> &str -> bool @ line shared, from shared, name shared
import_line : &Import -> String @ taken shared
moved : &str -> &str -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut at + mut certificate + mut changed + mut close + mut found + mut i + mut inside + mut j + mut k + mut last + mut skip + mut unchanged + diverge @ place shared, target_given shared
move_edits : &Located -> &Path -> &[String] -> Result<(Vec<Edit>, bool), String> ! fail String + io + mut at + mut changed + mut close + mut i + mut inside + mut j + mut k + mut last + mut skip + diverge @ located shared, target shared, to_module shared
identifiers : &str -> Vec<String> @ text shared
is_published : &str -> bool @ piece shared
past_blank : &str -> usize -> usize ! mut at @ raw shared, end shared
without_empty_blocks : &str -> String ! mut i + mut j + diverge @ text shared
with_imports : &Path -> &str -> &[String] -> String ! mut at + mut i + mut last + diverge @ path shared, raw shared, added shared
first_code_line : &Path -> &[&str] -> usize ! mut at + mut i + diverge @ path shared, lines shared
appended : &Path -> &str -> &str -> String ! mut close + mut i + mut inside + mut k + diverge @ path shared, raw shared, piece shared
dropping_import : &str -> &str -> &str -> &str -> Option<String> ! none + mut changed + mut skip @ raw shared, text shared, from shared, name shared
repointed : &str -> &str -> &str -> &str -> &str -> Option<String> ! none + mut changed @ raw shared, text shared, from shared, to shared, name shared
certified_move : &Path -> &[Edit] -> &str -> &str -> Result<Certificate, String> ! fail String + io + mut at + mut certificate + mut changed + mut close + mut found + mut i + mut inside + mut j + mut k + mut last + mut skip + mut unchanged + diverge @ root shared, edits shared, old_path shared, new_path shared
scratch_dir : &Path -> PathBuf ! io @ root shared
copy_sources : &Path -> &Path -> Result<(), String> ! fail String + io @ from shared, to shared
crate_rust : &Path -> Result<Vec<(String, String)>, String> ! fail String + io @ root shared
without_uses : &[(String, String)] -> &str -> &str -> String @ files shared, from shared, to shared
rustc_verdict : &Path -> &[(String, String)] -> Result<Option<String>, String> ! fail String + io @ dir shared, files shared
moved_hashes : &Path -> &Path -> (usize, Vec<String>) ! fail String + io + mut at + mut certificate + mut changed + mut close + mut found + mut i + mut inside + mut j + mut k + mut last + mut skip + mut unchanged + diverge @ before shared, after shared
all_hashes : &Path -> Vec<(String, String)> @ root shared
Located.root field
Located.file field
Located.segments field
Located.name field
Import.lead field
Import.path field
Import.entries field
Import.dotted field
hash vh1:7aa4e74385e166a34b80d884eaf05f2010faaf2b3c8a96c10575938ff890322e Located
hash vh1:4079992f36fb0491751fb063686b5e708c99d5d02aa700dc7139236f1318f166 is_module_path
hash vh1:e4f020054aeff3f9688bfdaa5bc87c092b36c52b574893adbff147318a2e3310 located_name
hash vh1:2d4c4d727fd4312aad5a3b2d351b5950a5269a0f3b838adc5f4c256a20e353fc Import
hash vh1:2bc1deeef281d455b6ce428d32ec452b537bc82cdc616b677715c3f815751109 import_of
hash vh1:be8c3a25e722e725ad560673e09fd73799f03b4a1f0a257d4dcafa033a0d92cd moved
