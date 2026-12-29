# voltaic interface 1.0 — generated, do not edit
edition 4.0
manifest : Project -> String @ it shared
read : &Path -> Result<Project, String> ! fail String + io @ root shared
find_root : &Path -> Option<PathBuf> ! none + mut at + diverge @ start shared
is_manifest : &Value -> &Path -> bool @ package shared, canonical shared
is_library : &Value -> bool @ target shared
text_at : &Value -> &str -> Option<String> ! none @ value shared, key shared
quoted : &str -> String @ text shared
dependency_line : &Value -> Option<String> ! none @ dependency shared
located_at : &Value -> Option<String> ! none @ dependency shared
choose : Option<PathBuf> -> bool -> Result<Option<Project>, String> ! fail String + io + mut at + diverge @ named shared, standalone shared
Project.root field
Project.name field
Project.library field
Project.lock field
Project.dependencies field
Project.manifest method
Project.read method
hash vh1:ac38965a6a71c868386adf0f1a4a46dc156061ac3ff4fac7e2cfdde8540a8056 Project
hash vh1:4c34f626b96eaae61340883fc7b78dc5463d44a358cfab8eff00c6e202423895 Project::manifest
hash vh1:efe569249ebf35a258f5a521554879b3a1b19983e300c3dcf0e89de61f149c0a find_root
hash vh1:4890b754e3fccd835962c7c4a0ded0c310f1b06b438050e8dfb813be5085b246 Project::read
hash vh1:43df078301d0571dbea49a1d71108ac9778b98aadaa45df60be3a03938db1b1e dependency_line
hash vh1:031984ec89c49acbf77343142bd4979362ef93276e59e05ccc48b29a64eaf62a choose
