# voltaic interface 1.0 — generated, do not edit
edition 4.0
new_command : &[String] -> Result<(), String> ! fail String + io @ raw shared
write_template : &Path -> &str -> &str -> &str -> &str -> &str -> Result<(), String> ! fail String + io @ root shared, relative shared, text shared, name shared, version shared, program shared
template : bool -> [(&'static str, &'static str); 5] @ plain shared
occupied : &Path -> bool ! io @ root shared
valid_name : &str -> bool @ name shared
hash vh1:48fb156ca3400230fd06712cc5c0ae20cfaad06af1ca529c93db362674198bcb new_command
hash vh1:ea1542d75061c6b2c2fde5c9e521673cbec37d15efa65d75b98940386823c040 template
hash vh1:606f329ba782eeccef05794f25a73d498b3deedf7df49a6a9fa00d778957f82b occupied
hash vh1:b3f1e014fdb21d959e5ee3b5dc9e54aa4583eb5ed295379732c258c4fd5cfdcd valid_name
