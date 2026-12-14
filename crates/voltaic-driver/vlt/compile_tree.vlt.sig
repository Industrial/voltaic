# voltaic 2 signature sidecar — generated, do not edit
emit_file : &Path -> &str -> Result<Emitted, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ source shared, label shared
emit_file_with : &Path -> &str -> bool -> Result<Emitted, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ source owned, label shared, for_verifier shared
compile_tree : &Path -> &Path -> Result<Compiled, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io + diverge @ src shared, out shared
settle : &Path -> &Emitted -> Result<(), Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ target shared, emitted shared
map_beside : &Path -> PathBuf @ target shared
differs : &Path -> &str -> bool ! io @ target shared, content shared
write_changed : &Path -> &str -> std::io::Result<bool> ! io @ target shared, content shared
vlt_tree : &Path -> Vec<PathBuf> ! io + diverge @ root shared
orphans : &Path -> &Path -> Vec<PathBuf> ! io + diverge @ src shared, out shared
orphan_sidecars : &Path -> Vec<PathBuf> ! io + diverge @ src shared
prune : &Path -> &Path -> () ! io + diverge @ root shared, removed shared
gather : &Path -> &str -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, suffix shared, into shared
Emitted.r#rust field
Emitted.map field
Emitted.warnings field
