# voltaic interface 1.0 — generated, do not edit
edition 4.0
classify : &str -> Input @ text shared
bound_name : &str -> Option<String> ! none @ text shared
opens_block : &str -> bool @ line shared
is_signature : &str -> bool @ line shared
parse_repl_args : &[String] -> Result<Options, String> ! fail String @ args shared
repl_args_from : &[String] -> &mut Options -> Result<(), String> ! fail String @ args shared, options owned
repl_command : &[String] -> Result<(), String> ! fail String + io + diverge @ args shared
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
hash vh1:1799ce9ae276c1f2316706ac143cb2fa2af98888296a72a20e1a64e4c5243c26 parse_repl_args
hash vh1:d172b7d2309223222d6096e1f53e528809fa3e3550eb10f4aebba1250d5e079d repl_command
hash vh1:07f57bf4ec7f4f5d80c8d50528a4b791a1f8b8f06f25bb2e972a7050538d12f3 step
