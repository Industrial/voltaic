# voltaic 2 signature sidecar — generated, do not edit
state_help : &Program -> Diagnostic -> Diagnostic ! mut shown @ program shared, found owned
states_with : &[Item] -> &str -> &str -> Vec<String> @ items shared, head shared, named shared
concrete : &TypeApp -> bool @ target shared
declares : &[ClassMember] -> &str -> bool @ members shared, named shared
method_named : &ClassMember -> &str -> bool @ __vlt_a0 shared, named shared
between : &str -> &str -> &str -> Option<String> ! none @ text shared, open shared, close shared
marker_lines : &Program -> String @ program shared
mark_markers : &mut Program -> &std::path::Path -> () ! io + mut paths @ program shared, from shared
markers_in : &str -> &str -> Option<String> ! none @ text shared, named shared
