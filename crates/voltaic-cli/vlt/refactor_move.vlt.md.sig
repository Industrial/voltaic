# voltaic 2 signature sidecar — generated, do not edit
is_module_path : &str -> bool @ place shared
located_name : &str -> Result<Located, String> ! fail String @ place shared
crate_root : PathBuf
module_file : &Path -> &[String] -> Option<PathBuf> ! none @ root shared, segments shared
module_of : &Path -> &Path -> Option<Vec<String>> ! none @ root shared, file shared
bare : &str -> Option<String> ! none @ shown shared
module_text : &[String] -> String @ segments shared
import_of : &str -> Option<Import> ! none @ line shared
entry_name : &str -> &str @ entry owned
entry_local : &str -> &str @ entry owned
names_from : &str -> &str -> &str -> bool @ line shared, from shared, name shared
import_line : &Import -> String @ taken shared
moved : &str -> &str -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut at + mut certificate + mut changed + mut close + mut i + mut inside + mut j + mut k + mut last + mut skip + mut unchanged + diverge @ place shared, target_given shared
move_edits : &Located -> &Path -> &[String] -> Result<(Vec<Edit>, bool), String> ! fail String + io + mut at + mut changed + mut close + mut i + mut inside + mut j + mut k + mut last + mut skip + diverge @ located shared, target shared, to_module shared
identifiers : &str -> Vec<String> @ text shared
is_published : &str -> bool @ piece shared
past_blank : &str -> usize -> usize ! mut at @ raw shared, end shared
without_empty_blocks : &str -> String ! mut i + mut j + diverge @ text shared
with_imports : &Path -> &str -> &[String] -> String ! mut i + mut last + diverge @ path shared, raw shared, added shared
first_code_line : &Path -> &[&str] -> usize ! mut i + diverge @ path shared, lines shared
appended : &Path -> &str -> &str -> String ! mut close + mut i + mut inside + mut k + diverge @ path shared, raw shared, piece shared
dropping_import : &str -> &str -> &str -> &str -> Option<String> ! none + mut changed + mut skip @ raw shared, text shared, from shared, name shared
repointed : &str -> &str -> &str -> &str -> &str -> Option<String> ! none + mut changed @ raw shared, text shared, from shared, to shared, name shared
certified_move : &Path -> &[Edit] -> &str -> &str -> Result<Certificate, String> ! fail String + io + mut at + mut certificate + mut changed + mut close + mut i + mut inside + mut j + mut k + mut last + mut skip + mut unchanged + diverge @ root shared, edits shared, old_path shared, new_path shared
scratch_dir : &Path -> PathBuf ! io @ root shared
copy_sources : &Path -> &Path -> Result<(), String> ! fail String + io @ from shared, to shared
crate_rust : &Path -> Result<Vec<(String, String)>, String> ! fail String + io @ root shared
without_uses : &[(String, String)] -> &str -> &str -> String @ files shared, from shared, to shared
rustc_verdict : &Path -> &[(String, String)] -> Result<Option<String>, String> ! fail String + io @ dir shared, files shared
moved_hashes : &Path -> &Path -> (usize, Vec<String>) ! fail String + io + mut at + mut certificate + mut changed + mut close + mut i + mut inside + mut j + mut k + mut last + mut skip + mut unchanged + diverge @ before shared, after shared
all_hashes : &Path -> Vec<(String, String)> @ root shared
Located.root field
Located.file field
Located.segments field
Located.name field
Import.lead field
Import.path field
Import.entries field
Import.dotted field
