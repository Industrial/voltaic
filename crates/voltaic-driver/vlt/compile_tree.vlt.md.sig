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
hash vh1:f162b6eacf546f7247d9dd61d8871836ded130d7dacb91182dd5a99ab05602b1 emit_file
hash vh1:b13947b72e400eb95a91e603f0aacd2655159d403badc87361ecac009843ca31 emit_file_with
hash vh1:fc622567db4cda68bc0bbd2a850df5b458f0bfab1a517bdf02a2b865c0eb0db7 emit_file_beside
hash vh1:ffa5e705704e8f109dd622dc1e3bae785ce82197a5ecb14907a196bad7f3ae30 GEN_CACHE_VARIABLE
hash vh1:c4f37ce649ee02f3dc5d1d67b815dde17636196a6cb43f481317ba8a636db643 GenCache
hash vh1:2b5592d2526650e7b074e04d29a8d66594e653e994c7c8c5240b6d5af06c45a7 GenCache::at
hash vh1:7f4f11827449601404c316b3119ccda2a1b5c26d0c16a5eac786995fd903f84c GenCache::for_output
hash vh1:814cd7450ff861299240cd58bf01cb691f1cc8657cfca8de42acec8e71a2044c gen_cache_dir
hash vh1:4eee2934369239a53000189db01a04f6501fe7beae3d4520a7bb6e8ea4b0ed55 emit_file_cached
hash vh1:cef8634dd85b6e378c2fb2a07d754f62f0bdd9760fd6cd1f6faf30b9011e16a6 compile_tree
hash vh1:ecfc5de23c2ae655f68826fa126a42430676f6f1b9f1babcf4a5f319c99dfefa map_beside
hash vh1:794304fcbe7a80dcaec74cf97e08c83e454f5a32dfb09d7fc1682cce4fbdf4e8 differs
hash vh1:cbcbb0a15a28137cf000b02ced22183b67dfd1d72ef731b08b26da4c6bba5089 write_changed
hash vh1:45452a6e731fa91cec968ef444ae843bdba593b0b784ae031c08b6e92367502d vlt_tree
hash vh1:a07182ac34055ecb2518d1f146c760d5ccd534c15a4de80117724f4addc94a13 orphans
hash vh1:85a27fb6fd6673db6a96a6908f42e29836339121ebb58c56dd97e1096945c3b3 orphan_sidecars
hash vh1:937ab029b4617fc87b7564605af1dc1c3441d1765842bccca81958f4dbbc186d prune
