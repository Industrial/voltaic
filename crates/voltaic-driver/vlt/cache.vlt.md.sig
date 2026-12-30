# voltaic interface 1.0 — generated, do not edit
edition 4.0
cache_key : &str -> &[PathBuf] -> &Fingerprint -> blake3::Hash ! io @ source shared, upstream shared, fingerprint shared
fp : Fingerprint
as_bytes : Fingerprint -> &[u8; 32] @ it shared
current : Fingerprint ! io
now : u128 ! io
r#of : &[u8] -> Fingerprint @ bytes owned
report : ?73 -> &str -> bool -> () @ it shared, __vlt_a1 shared, __vlt_a2 shared
report : Collect -> &str -> bool -> () @ it shared, label shared, hit shared
report : Silent -> &str -> bool -> () @ it shared, _label shared, _hit shared
paths : Store -> &blake3::Hash -> (PathBuf, PathBuf, PathBuf, PathBuf) @ it shared, key shared
get : Store -> &blake3::Hash -> Option<Cached> ! none + io @ it shared, key shared
put : Store -> &blake3::Hash -> &Cached -> () ! io @ it shared, key shared, cached shared
new : &Path -> Store ! io + panic @ out shared
at : &Path -> Store @ dir shared
new : &str -> Dir ! io + panic @ tag shared
drop : Dir -> () ! io @ it unique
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
instance CacheReporter Collect
instance CacheReporter Silent
instance Drop Dir
CacheReporter.report requires &self -> &str -> bool -> ()
hash vh1:a30d8abc852491c1ed25667e1098de41b61c52c8327be4ad4b1e173dc8ef09af cache_key
hash vh1:fdd185b7922690f238160151e0aa9d692476492e60d84de1c421c916b0bd1763 Fingerprint
hash vh1:b651990360dba2fb34d27aa70c2c094c85a1f5a75049785796cacd4a631ee0c1 Fingerprint::as_bytes
hash vh1:80af08a86ab8c7eb18f75bec4e4dbe38bac28ec7527dc6adbd898b8d1f832a5c Fingerprint::current
hash vh1:83b51c8baafec05302edd5582e64b9f8f6b6b63107050cb63f6ec6262a162883 Fingerprint::r#of
hash vh1:59fcff25733786b58d43dda5f6ec06f7a2c859ad7841e2054d3c2072625b9df6 CacheReporter
hash vh1:18fe13a78464cf915742c5e466df2649d04ef1ff000222756daa93e04d6873a9 Silent
hash vh1:dcefa7881c4ab6a526d5eba71ee4a231de7cff9edc8d553164f5a525e97080a9 Store
hash vh1:7b26483690cb4c46394ba051161ec33d9c86548bbc9daac2b652b89a1cdd5622 Store::get
hash vh1:9025c73adf163b9f0cf8049b6202cdc5c93035528088ad8cf0357eb251729de7 Store::put
hash vh1:7170add1e023c6a650c99f0d268aa78c4dc53bc61dccc7ad38ecae2f0448ad8c Store::new
hash vh1:03ceae80f629b4e9cd0caa4e95e5d070b76f820ab164702003d86425819e5d95 Store::at
hash vh1:436f1a4156609ca3a3a1c06ef31d7f8046332c115be205e117913f81659216f6 Cached
hash vh1:b87a7a59426bd0a3dcca2b9ee51a60a7bb50b52b6d0e824317788a11f02b7576 encode_warnings
hash vh1:2db2bfa17fab07a4e4dbcb2f146f586804488b255f7fe06859d363da0447a385 decode_warnings
