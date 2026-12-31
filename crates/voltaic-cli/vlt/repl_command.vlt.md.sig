# voltaic interface 1.0 — generated, do not edit
edition 4.0
classify : &str -> Input @ text shared
bound_name : &str -> Option<String> ! none @ text shared
opens_block : &str -> bool @ line shared
is_signature : &str -> bool @ line shared
parse_repl_args : &[String] -> Result<Options, String> ! fail String + mut i + diverge @ args shared
repl_command : &[String] -> Result<(), String> ! fail String + io + mut i + diverge @ args shared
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
hash vh1:61c70bd4fd2261788c716227203253d5495424104e1725435d46dfdb685baa11 parse_repl_args
hash vh1:1ec4a328528783e81d78de705fc08eb3695bf306234d096cc64b3b35144cb6af repl_command
hash vh1:8936efd2a50a66c8f9cd9acb7c692b45b5bf3ecf9b2a748fd1e253a1213ef108 step
