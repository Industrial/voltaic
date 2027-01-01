# voltaic interface 1.0 — generated, do not edit
edition 4.0
manifest : Project -> String @ it shared
read : &Path -> Result<Project, String> ! fail String + io @ root shared
find_root : &Path -> Option<PathBuf> ! none @ start shared
is_manifest : &Value -> &Path -> bool @ package shared, canonical shared
is_library : &Value -> bool @ target shared
text_at : &Value -> &str -> Option<String> ! none @ value shared, key shared
quoted : &str -> String @ text shared
dependency_line : &Value -> Option<String> ! none @ dependency shared
located_at : &Value -> Option<String> ! none @ dependency shared
choose : Option<PathBuf> -> bool -> Result<Option<Project>, String> ! fail String + io @ named shared, standalone shared
Project.root field
Project.name field
Project.library field
Project.lock field
Project.dependencies field
Project.manifest method
Project.read method
hash vh1:ac38965a6a71c868386adf0f1a4a46dc156061ac3ff4fac7e2cfdde8540a8056 Project
hash vh1:4c34f626b96eaae61340883fc7b78dc5463d44a358cfab8eff00c6e202423895 Project::manifest
hash vh1:9f5088fccb4dfc0dd1b1b3ba3b037d94a597585a7b9fca678852b9f7e035fa7a find_root
hash vh1:201ad1fcff5efcdf5ea6f50296a5ecf86c3dc8a6f8a978b4c1bd04446c9a3d4d Project::read
hash vh1:c215b92b154945e9959eb95d55deac15fd0d02ebb0aff2accbef4c4a924325ab dependency_line
hash vh1:23b95be3164ff0690bfcddf5e88bc858e262c3ddca1ba40fa39d6d20341b2c6a choose
