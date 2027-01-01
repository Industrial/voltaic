# voltaic interface 1.0 — generated, do not edit
edition 4.0
prefix_message : &str -> &str -> &str -> String @ callee shared, op shared, operand shared
prefix_help : &str -> &str -> &str -> String @ callee shared, op shared, operand shared
prefix_sites : &str -> Option<&Program> -> Vec<(Span, String, String, String)> ! mut at + diverge @ source shared, program shared
starts_operand : &TokenKind -> bool @ __vlt_a0 shared
declared_functions : Option<&Program> -> Vec<String> @ __vlt_a0 shared
declared_members : Option<&Program> -> Vec<String> @ __vlt_a0 shared
match_function : &Item -> bool -> Option<String> ! none @ item shared, member shared
TAKES_ONE : &[&str]
hash vh1:0b7b9a3ca4b068d416d384f715006d07edb981b25596562f2a9c625e8e75d5d0 TAKES_ONE
hash vh1:59337477525faba321838ccfd51835ebdf895479ed323e592c9b945d172f8021 prefix_message
hash vh1:b94352a67dd6a02be8a4a3061eb0082e1a6f9484fc294a1174bdb1e8e9c828ab prefix_help
hash vh1:5155441ee6257b5b96022eee9acd890b273c6583da2ab11c13ea3d64cea36c38 prefix_sites
