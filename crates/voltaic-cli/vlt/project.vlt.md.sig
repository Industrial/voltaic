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
hash vh1:ac21ce24a0d7c41cab99a47aa7b4a1b1ae50aedb443e2cf101ec7c1023e279a2 Project::read
hash vh1:cc12de43c508722cdcdedde18b83f8dfe58082f571358260be9eff57cdf20a7d dependency_line
hash vh1:00c85bdbec93710b213f93f6f888ef7f960258c1d6817f07536e6f6a2b9afbfd choose
