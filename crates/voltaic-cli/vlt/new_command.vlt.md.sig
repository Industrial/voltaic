# voltaic interface 1.0 — generated, do not edit
edition 4.0
new_command : &[String] -> Result<(), String> ! fail String + io + mut refused @ raw shared
template : bool -> [(&'static str, &'static str); 5] @ plain shared
occupied : &Path -> bool ! io @ root shared
valid_name : &str -> bool @ name shared
hash vh1:6788d9bd3f03ae35d5997887d0210b6b63c7cdae7ec849ea6f5106588b33df38 new_command
hash vh1:ea1542d75061c6b2c2fde5c9e521673cbec37d15efa65d75b98940386823c040 template
hash vh1:606f329ba782eeccef05794f25a73d498b3deedf7df49a6a9fa00d778957f82b occupied
hash vh1:b3f1e014fdb21d959e5ee3b5dc9e54aa4583eb5ed295379732c258c4fd5cfdcd valid_name
