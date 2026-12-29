# voltaic interface 1.0 — generated, do not edit
edition 4.0
state_help : &Program -> Diagnostic -> Diagnostic ! mut shown @ program shared, found owned
states_with : &[Item] -> &str -> &str -> Vec<String> @ items shared, head shared, named shared
concrete : &TypeApp -> bool @ target shared
declares : &[ClassMember] -> &str -> bool @ members shared, named shared
method_named : &ClassMember -> &str -> bool @ __vlt_a0 shared, named shared
between : &str -> &str -> &str -> Option<String> ! none @ text shared, open shared, close shared
marker_lines : &Program -> String @ program shared
mark_markers : &mut Program -> &std::path::Path -> () ! io + mut paths @ program shared, from shared
markers_in : &str -> &str -> Option<String> ! none @ text shared, named shared
hash vh1:dd1ae2fb13a2e581093f4bda7b4d399be81fe0eaa0c591676e34a7b8e0e70efd state_help
hash vh1:aa29a952403f6e9d613f1b02113d9a058e68d08b966aa7166f5fb288369117fd marker_lines
hash vh1:78989105a5c498bb1e2ab89d9a7b20766b46574f7f7b538974d7ee3052aacb6e mark_markers
