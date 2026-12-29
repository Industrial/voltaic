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
hash vh1:8f80a46414dd92b84eb0ed3bb58b3918745e437d7238aecd2131c8c307be2092 classify
hash vh1:1a2cb86ed2dcf459ba24e01bd1734b70e21c221402c769d207b61fd1d15d340a bound_name
hash vh1:bc8136e9a749804b7ff54110f53d3e7a55537464950fc07197bb721e62c0ced1 opens_block
hash vh1:cfd8efb206316bc30988dcf26a0dbfbc819dd7a183c305e9e0cc407b33c17f8d is_signature
hash vh1:61c70bd4fd2261788c716227203253d5495424104e1725435d46dfdb685baa11 parse_repl_args
hash vh1:099301aa6cc3219eb0ed9ec276f58a01436ed4361c9b14fc94052fc706ac29e5 repl_command
hash vh1:f599897a04ee037bd00855b642960fb81591fe2fd0a5f2e367759e0807810a48 step
