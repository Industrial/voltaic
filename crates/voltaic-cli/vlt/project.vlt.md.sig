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
hash vh1:a2d18cc1d07c52b9f2787a795a4d76e1c2d2743483727c000f6864407521e2bf find_root
hash vh1:201ad1fcff5efcdf5ea6f50296a5ecf86c3dc8a6f8a978b4c1bd04446c9a3d4d Project::read
hash vh1:c215b92b154945e9959eb95d55deac15fd0d02ebb0aff2accbef4c4a924325ab dependency_line
hash vh1:0a83b9da614644211acc5c64b418530d178c9c40cd8d45818a85a67fe05bb038 choose
