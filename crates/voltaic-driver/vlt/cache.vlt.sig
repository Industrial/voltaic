# voltaic 2 signature sidecar — generated, do not edit
cache_key : &str -> &[PathBuf] -> &Fingerprint -> blake3::Hash ! io @ source shared, upstream shared, fingerprint shared
fp : Fingerprint
as_bytes : Fingerprint -> &[u8; 32] @ it shared
current : Fingerprint ! io
now : u128 ! io
r#of : &[u8] -> Fingerprint @ bytes owned
report : ?56 -> &str -> bool -> () @ it shared, __vlt_a1 shared, __vlt_a2 shared
report : Collect -> &str -> bool -> () @ it shared, label shared, hit shared
report : Silent -> &str -> bool -> () @ it shared, _label shared, _hit shared
paths : Store -> &blake3::Hash -> (PathBuf, PathBuf, PathBuf, PathBuf) @ it shared, key shared
get : Store -> &blake3::Hash -> Option<Cached> ! none + io @ it shared, key shared
put : Store -> &blake3::Hash -> &Cached -> () ! io @ it shared, key shared, cached shared
new : &Path -> Store ! io + panic @ out shared
at : &Path -> Store @ dir shared
new : &str -> Dir ! io + panic @ tag shared
drop : Dir -> () ! io @ it shared
entry : Cached
encode_warnings : &[Diagnostic] -> String @ warnings shared
decode_warnings : &str -> &str -> &str -> Option<Vec<Diagnostic>> ! none + mut last + diverge @ text shared, path shared, source shared
opening : &str -> &str -> &str -> Option<Diagnostic> ! none @ header shared, path shared, source shared
escape_field : &str -> String @ text shared
unescape_field : &str -> String ! diverge @ text shared
warned : Diagnostic
Fingerprint.0 field
Fingerprint.as_bytes method
Fingerprint.current method
Fingerprint.now method
Fingerprint.r#of method
Collect.0 field
Collect.report method
Silent.report method
Store.dir field
Store.paths method
Store.get method
Store.put method
Store.new method
Store.at method
Dir.0 field
Dir.new method
Dir.drop method
Cached.r#rust field
Cached.map field
Cached.warnings field
Cached.artifact field
CacheReporter.report requires &self -> &str -> bool -> ()
