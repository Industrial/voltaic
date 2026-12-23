# voltaic 2 signature sidecar — generated, do not edit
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
