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
hash vh1:81e029a51fa29c4844a5b034df30757700baa7786ceafdce53a5c1e4d80bc327 classify
hash vh1:aee60835602ede905b51dacd7038b9f99b84521d506ba3f815bcd9b8a75f3ed8 bound_name
hash vh1:bc8136e9a749804b7ff54110f53d3e7a55537464950fc07197bb721e62c0ced1 opens_block
hash vh1:cfd8efb206316bc30988dcf26a0dbfbc819dd7a183c305e9e0cc407b33c17f8d is_signature
hash vh1:ab7484fde405278929e0021a597309669d333082f4db0eefb9b1ba0e68709ccd parse_repl_args
hash vh1:0e0c3b58605f8346984c61966f7d6b6638aed75c44c91a6786121ca15658ad89 repl_command
hash vh1:1eedde8899c8927c68a33d433dd238876723a5463517ba2b7acf6b00ef1f51ae step
