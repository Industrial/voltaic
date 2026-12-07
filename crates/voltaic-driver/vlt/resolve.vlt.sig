# voltaic 2 signature sidecar — generated, do not edit
crate_of : &str -> Option<String> ! none @ path owned
workspace_above : &Path -> Option<PathBuf> ! none + mut climbed + mut here @ from shared
sidecars_of : &Path -> &str -> Vec<PathBuf> ! io @ root shared, named shared
gather : &Path -> &mut Vec<PathBuf> -> () ! io @ dir shared, into shared
upstream : &Program -> &Path -> Declarations ! io + mut climbed + mut here @ program shared, from shared
upstream_requirements : &Program -> &Path -> Vec<Requirement> ! io + mut climbed + mut here @ program shared, from shared
head_of : &str -> &str -> &str -> Option<voltaic_ast::SignatureHead> ! none @ class_name shared, name shared, written shared
requirement_sidecars : &Program -> &Path -> Vec<PathBuf> ! io + mut climbed + mut here @ program shared, from shared
own_sidecar : &Path -> PathBuf @ from shared
vlt_above : &Path -> Option<PathBuf> ! none + mut climbed + mut here @ from shared
FOREIGN : &[&str]
