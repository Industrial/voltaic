# voltaic 2 signature sidecar — generated, do not edit
compile_dir : &Path -> &Path -> Result<Compiled, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io + mut leading + panic @ src shared, out shared
included_text : &str -> String ! mut leading @ text shared
plain_comment : &str -> String @ rest shared
compile_file : &Path -> &Path -> &Store -> &Fingerprint -> bool -> Result<Outcome, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io + mut leading + panic @ source owned, out shared, store shared, fingerprint shared, included shared
write_outputs : &Path -> &Path -> &str -> &Cached -> Result<PathBuf, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io + panic @ source shared, out shared, path shared, content shared
rerun_directives : Compiled -> Vec<String> @ it shared
is_empty : Compiled -> bool @ it shared
vlt_in : &Path -> Vec<PathBuf> ! io @ dir shared
r#with : &str -> &[&str] -> Dir ! io + panic @ tag shared, names shared
drop : Dir -> () ! io @ it unique
compile_dir_with : &Path -> &Path -> &dyn CacheReporter -> Result<Compiled, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io + mut leading + panic @ src shared, out shared, reporter shared
compile_included_with : &Path -> &Path -> &dyn CacheReporter -> Result<Compiled, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io + mut leading + panic @ src shared, out shared, reporter shared
compile_dir_as : &Path -> &Path -> &dyn CacheReporter -> bool -> Result<Compiled, Vec<Diagnostic>> ! fail Vec<Diagnostic> + io + mut leading + panic @ src shared, out shared, reporter shared, included shared
Outcome.written field
Outcome.was_cached field
Compiled.inputs field
Compiled.outputs field
Compiled.rerun_directives method
Compiled.is_empty method
Dir.0 field
Dir.r#with method
Dir.drop method
