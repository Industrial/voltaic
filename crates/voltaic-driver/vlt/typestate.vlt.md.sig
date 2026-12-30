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
hash vh1:749b1df380d44054a69c7a8426acc2c7dc9946681810388c9e677de684e566b1 state_help
hash vh1:aa29a952403f6e9d613f1b02113d9a058e68d08b966aa7166f5fb288369117fd marker_lines
hash vh1:d9c008eece1ae1671a20646dfd9273fdb59be8db1b9add3f633e94548233c55f mark_markers
