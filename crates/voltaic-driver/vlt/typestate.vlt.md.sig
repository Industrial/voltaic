# voltaic interface 1.0 — generated, do not edit
edition 4.0
state_help : &Program -> Diagnostic -> Diagnostic ! mut shown @ program shared, found owned
states_with : &[Item] -> &str -> &str -> Vec<String> @ items shared, head shared, named shared
concrete : &TypeApp -> bool @ target shared
declares : &[ClassMember] -> &str -> bool @ members shared, named shared
method_named : &ClassMember -> &str -> bool @ __vlt_a0 shared, named shared
between : &str -> &str -> &str -> Option<String> ! none @ text shared, open shared, close shared
hash vh1:dd1ae2fb13a2e581093f4bda7b4d399be81fe0eaa0c591676e34a7b8e0e70efd state_help
