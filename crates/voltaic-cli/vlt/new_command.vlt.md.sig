# voltaic 2 signature sidecar — generated, do not edit
new_command : &[String] -> Result<(), String> ! fail String + io @ raw shared
template : bool -> [(&'static str, &'static str); 5] @ plain shared
occupied : &Path -> bool ! io @ root shared
valid_name : &str -> bool @ name shared
