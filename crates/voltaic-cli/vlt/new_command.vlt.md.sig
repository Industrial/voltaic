# voltaic interface 1.0 — generated, do not edit
edition 4.0
new_command : &[String] -> Result<(), String> ! fail String + io @ raw shared
write_template : &Path -> &str -> &str -> &str -> &str -> &str -> Result<(), String> ! fail String + io @ root shared, relative shared, text shared, name shared, version shared, program shared
template : bool -> [(&'static str, &'static str); 5] @ plain shared
occupied : &Path -> bool ! io @ root shared
valid_name : &str -> bool @ name shared
hash vh1:88347971e2722b6f514578c821d78d18846963b81e40264a6d8231d3a30ba914 new_command
hash vh1:ea1542d75061c6b2c2fde5c9e521673cbec37d15efa65d75b98940386823c040 template
hash vh1:606f329ba782eeccef05794f25a73d498b3deedf7df49a6a9fa00d778957f82b occupied
hash vh1:93b3be8b4ae5c302f7504f01e4954927b73c296f1f6198ca854ebb92705655ec valid_name
