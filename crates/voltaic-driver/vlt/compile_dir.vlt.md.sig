# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
instance Drop Dir
hash vh1:dfaae1d9dcf7e935a30ed03255e694a07b9611f1628997dabe06e142c8f2829d compile_dir
hash vh1:20eef69064053928407208be21f45d3174e4d64599efbc5b9b626d9438690fbb included_text
hash vh1:f95c44bfa82e5e8c74c8f290800bd41bda8e433222538e4b4b32a732c02b987f compile_file
hash vh1:a133913b49c519767f43e47fa3f91cc7426522b36f8e45c7a5f05c4dca1be3ef Outcome
hash vh1:a817821e6af3a80c94c6f3f3b8bd80e8f720bbdf944b50433f6fae5054d406cb write_outputs
hash vh1:1abf52a98d98c19496a688604ba1966fe734b26dcfe7cc24bd2bfe94b5c9a1c4 Compiled
hash vh1:32fbdc1f8f8d67c1627dab9464aed713a2e09f9f58f2fb1b0e2a27a7a324e7ee Compiled::rerun_directives
hash vh1:22857ce1e00eddfb3a9a23c6abd882cdb61e8f1804309b934f77ddc20297e6a2 Compiled::is_empty
hash vh1:1e98a238caa808c398b6b476d351d4db4a57490ad90db4fb21d47172403078d5 vlt_in
hash vh1:3b2ff09c5d064326f9d02c6a529130200d693931f74d574b857d8cd8234fa9ad compile_dir_with
hash vh1:8db1b7bfd26b17b8f8c82735dff10d82231b7059574511f4655e4c29fbae4770 compile_included_with
