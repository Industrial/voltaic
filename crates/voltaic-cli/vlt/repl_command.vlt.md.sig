# voltaic interface 1.0 — generated, do not edit
edition 4.0
classify : &str -> Input @ text shared
bound_name : &str -> Option<String> ! none @ text shared
opens_block : &str -> bool @ line shared
is_signature : &str -> bool @ line shared
parse_repl_args : &[String] -> Result<Options, String> ! fail String + mut i + mut refused + diverge @ args shared
repl_command : &[String] -> Result<(), String> ! fail String + io + mut i + mut refused + diverge @ args shared
handle : &mut Session -> &str -> bool ! io @ session shared, text shared
prompt : bool -> &str -> () ! io @ interactive shared, text shared
step : &mut Session -> &str -> Result<bool, String> ! fail String + io @ session shared, text shared
Input.0 field
Input.name field
Input.text field
Input.Definition variant 1
Input.Value variant 2
Input.Expression variant 1
Input.Command variant 1
hash vh1:5767ea51bfd032e3e4c3810b95fa391beeddb5de4cfe7fdf57d4e56bb9d15585 Input
hash vh1:266a3a3805ab5b4247b7440312460600d8b0284e5baca915d7b98653913647b0 classify
hash vh1:de7dc26607bfdf7ec247c449ef9b582ce7fb965d63e22cce289508d9c8c764fc bound_name
hash vh1:14ccda6fda9f6dc0b1e19a8ed03eef57cfbfaea09bf9e9ee040c3d6afb316705 opens_block
hash vh1:2baa0d33ab4bf731dc50d7a7f9efa63c9f628eeb36246e143b72c8bade6b3aef is_signature
hash vh1:9bdaaa4a7d72f5ddcd7629016c02910b21656b0f80c0513b8a1a3415800f88c1 parse_repl_args
hash vh1:fc5df9afa611cf99c438177d5be149d63e52376ca1ddd098a4c91c43192b84fd repl_command
hash vh1:17eb42b57c55dcda44578ecde3b34d2ec9270eed300eeb5a7ec231e5b494c26b step
