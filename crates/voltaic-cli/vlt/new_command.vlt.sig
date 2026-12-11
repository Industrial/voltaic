# voltaic 2 signature sidecar — generated, do not edit
new_command : &[String] -> Result<(), String> ! fail String + io @ args shared
template : [(&'static str, &'static str); 4]
occupied : &Path -> bool ! io @ root shared
valid_name : &str -> bool @ name shared
