# voltaic 2 signature sidecar — generated, do not edit
prefix_message : &str -> &str -> &str -> String @ callee shared, op shared, operand shared
prefix_help : &str -> &str -> &str -> String @ callee shared, op shared, operand shared
prefix_sites : &str -> Option<&Program> -> Vec<(Span, String, String, String)> ! mut at + diverge @ source shared, program shared
starts_operand : &TokenKind -> bool @ __vlt_a0 shared
declared_functions : Option<&Program> -> Vec<String> @ program shared
declared_members : Option<&Program> -> Vec<String> @ program shared
match_function : &Item -> bool -> Option<String> ! none @ item shared, member shared
TAKES_ONE : &[&str]
