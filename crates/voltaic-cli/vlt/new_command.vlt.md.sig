# voltaic interface 1.0 — generated, do not edit
edition 4.0
new_command : &[String] -> Result<(), String> ! fail String + io @ raw shared
template : bool -> [(&'static str, &'static str); 5] @ plain shared
occupied : &Path -> bool ! io @ root shared
valid_name : &str -> bool @ name shared
hash vh1:cae01cce7143e6883cb3fd9d968d3294eecc808a84e13ceb11fc85b4fe4497f7 new_command
hash vh1:ea1542d75061c6b2c2fde5c9e521673cbec37d15efa65d75b98940386823c040 template
hash vh1:3f20b06a94e5ce2d04ea98926dd90b7b343bd36e823a7fbfb555b0132afdad13 occupied
hash vh1:0809926178462e9a920309011a1cacf187229a36fd348ab9d53f4924d800ac79 valid_name
