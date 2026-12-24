# voltaic 2 signature sidecar — generated, do not edit
names : ?19 -> &Program -> Vec<String> @ it shared, __vlt_a1 shared
artifact : ?22 -> &Program -> &str -> &Path -> &str -> &[String] -> String @ it shared, __vlt_a1 shared, __vlt_a2 shared, __vlt_a3 shared, __vlt_a4 shared, __vlt_a5 shared
emit_file : &Path -> &str -> Result<Emitted, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ source shared, label shared
emit_file_with : &Path -> &str -> bool -> Result<Emitted, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ source shared, label shared, for_verifier shared
emit_file_beside : &Path -> &str -> bool -> Option<&dyn Artifact> -> Result<Emitted, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ source owned, label shared, for_verifier shared, beside shared
at : &Path -> GenCache @ dir owned
for_output : &Path -> GenCache ! io @ out shared
gen_cache_dir : &Path -> PathBuf ! io @ out shared
emit_file_cached : &Path -> &str -> &GenCache -> Option<&dyn Artifact> -> Result<(Emitted, bool), Vec<Diagnostic>> ! fail Vec<Diagnostic> + io @ source shared, label shared, cache shared, beside shared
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
GEN_CACHE_VARIABLE : &str
Emitted.r#rust field
Emitted.map field
Emitted.warnings field
Emitted.artifact field
GenCache.store field
GenCache.fingerprint field
GenCache.at method
GenCache.for_output method
Artifact.names requires &self -> &Program -> Vec<String>
Artifact.artifact requires &self -> &Program -> &str -> &Path -> &str -> &[String] -> String
