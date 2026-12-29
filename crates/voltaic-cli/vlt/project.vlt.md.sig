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
hash vh1:cba9f253022f2aa5e40b8c831420faabe21d742c4464dcdf949b68fbef4d5623 Project::manifest
hash vh1:3dcedcb7d23532fbad5b3d85a2b3d147303d982ee32844962188cd3ca5ba82d9 find_root
hash vh1:8f18f9c7e2fa1be907c3842e2f318edb97a692a700d3fb4064e2fbc80ce4a314 Project::read
hash vh1:77c73ca4b17760aaf622c05c221a82823b1dfca9c6f43f7e5a196826243b96b7 dependency_line
hash vh1:6657e540879e6a7029047b629d3baebf69c2fbe469c8e0c31156913b33d221dd choose
