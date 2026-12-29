# voltaic interface 1.0 — generated, do not edit
edition 4.0
new_command : &[String] -> Result<(), String> ! fail String + io @ raw shared
template : bool -> [(&'static str, &'static str); 5] @ plain shared
occupied : &Path -> bool ! io @ root shared
valid_name : &str -> bool @ name shared
hash vh1:53c947dd87afc99eb4f32686ceafffd33491be37ac0e1483cc06c9a3b4f1f5f5 new_command
hash vh1:5177eb8e46c2ed57a31382ff65947241f958ca0bffa1eef9ad4aa1c6155f9d67 template
hash vh1:2f1509b8d46001779e603ef0a4c01a1e8410ecab852c80b6f7faec4c653a123c occupied
hash vh1:0809926178462e9a920309011a1cacf187229a36fd348ab9d53f4924d800ac79 valid_name
