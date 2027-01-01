# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:261860cff414595578364945113e1b64685dff4da8c98a7dedffe8c3cc6d1979 Emitted
hash vh1:dbea8f24bf3ca8e57280c285db65cba381fb8c860fda0dc8e6cb2e1b200f8f33 Artifact
hash vh1:6399aa0605bff571ff7b9dbf9eb4bb575e64433b11c0adb142bce4ded843f61d emit_file
hash vh1:9ebf56d68c250db6f1522fd720be1a6126dda150b032dc5bb812c92dbdd748a0 emit_file_with
hash vh1:4b9b4c91153e1ba4f871ccb0c4bd44975b7c3cd81aa525ba6534bee6d4b62e4f emit_file_beside
hash vh1:ffa5e705704e8f109dd622dc1e3bae785ce82197a5ecb14907a196bad7f3ae30 GEN_CACHE_VARIABLE
hash vh1:c4f37ce649ee02f3dc5d1d67b815dde17636196a6cb43f481317ba8a636db643 GenCache
hash vh1:2b5592d2526650e7b074e04d29a8d66594e653e994c7c8c5240b6d5af06c45a7 GenCache::at
hash vh1:ac74e746240037f6e9b28aba730aae48fc9a0d9f94111401e26f7eed982c0d94 GenCache::for_output
hash vh1:98c38074e463e5878d3a27f175262a08ef173e11f3dbdc3581800754aefb06b0 gen_cache_dir
hash vh1:620258ce997c2eb5030ca0d1387f31027b6752e78dce73f9daf101413eb55a11 emit_file_cached
hash vh1:05ad8afa9ba62abfa48439d5423ea2db40917731a6d9d845141c4db1285fd5e0 compile_tree
hash vh1:ecfc5de23c2ae655f68826fa126a42430676f6f1b9f1babcf4a5f319c99dfefa map_beside
hash vh1:794304fcbe7a80dcaec74cf97e08c83e454f5a32dfb09d7fc1682cce4fbdf4e8 differs
hash vh1:eb5b48fb7ca896d8f3ad5276c822434c1059b2992807fb0cf9456c19400c25ef write_changed
hash vh1:9ac7b929264ff8b71b166930df281bb152357de04394029a9e18c30acebd8759 vlt_tree
hash vh1:a6ca73387d56f640c6613f47e4522b7bedd7501763f1ad96c9904c1a648ab04c orphans
hash vh1:4935fbea7cfb70a7fdca4282a634366ea27dcca3ca479df702faca55e85d04cc orphan_sidecars
hash vh1:4e1bffbdb41d478d5fa131faa6f41845bf31c0f0e10a4dd24bb9978bb6dea930 prune
