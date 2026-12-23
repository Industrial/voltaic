# voltaic 2 signature sidecar — generated, do not edit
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
