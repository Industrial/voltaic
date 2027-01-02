# voltaic interface 1.0 — generated, do not edit
edition 4.0
diff_command : &[String] -> Result<(), String> ! fail String + io + mut extra + mut out + mut renamed @ args shared
narrowing : &Path -> &Path -> &[String] -> Result<Vec<String>, String> ! fail String @ root shared, here shared, named shared
inside_repository : &Path -> &Path -> &String -> Result<String, String> ! fail String @ root shared, here shared, one shared
changed_files : &Path -> &str -> &[String] -> Result<Vec<String>, String> ! fail String @ root shared, base owned, wanted shared
side : &Path -> Result<Side, String> ! fail String + io @ path shared
classified : &str -> &Path -> &Path -> Result<Vec<Row>, String> ! fail String + io + mut extra + mut out + mut renamed @ file shared, old_path shared, new_path shared
row : &str -> &str -> &str -> &str -> &str -> Row @ file shared, name shared, kind owned, before shared, after shared
slice_of : &str -> voltaic_ast::Span -> String @ text shared, span shared
text_of : &[(String, String)] -> &str -> String @ texts shared, name shared
same_under : &[(String, String)] -> &[(String, String)] -> &str -> &str -> bool @ was shared, now shared, old shared, new shared
with_api : &str -> Vec<Row> -> &[Finding] -> Vec<Row> ! mut extra + mut out @ file shared, rows shared, findings shared
printed : &[Row] -> () ! io @ rows shared
document : &[Row] -> Value @ rows shared
row_json : &Row -> Value @ one shared
PROVES : &str
Row.file field
Row.name field
Row.row field
Row.before field
Row.after field
Row.from field
Row.bump field
Side.hashes field
Side.texts field
Side.normalised field
Side.interface field
hash vh1:66e6c9e3e7bee0b337fe47da6de537c04d1a0c2c06cacabac246b4db4cfd5152 PROVES
hash vh1:eb462486213bf99a602dcbf73c4379a9ad61080e44e609cbc10288167837f263 Row
hash vh1:aa73353af7516075f3635920c1e05a7154050bdec546f88ecca485d27c50f1b7 diff_command
