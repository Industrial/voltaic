# voltaic 2 signature sidecar — generated, do not edit
argument_label : &mut Parser -> Option<Ident> ! none @ p shared
record_labels : &mut Parser -> &Expr -> Vec<(usize, Ident, Span)> -> () @ p shared, built shared, labelled shared
arg_labels : &[LabelUse] -> Vec<ArgLabel> @ uses shared
check_labels : &[Item] -> &[LabelUse] -> Vec<ParseError> ! mut named + diverge @ items shared, uses shared
label_error : &[Item] -> &LabelUse -> Option<ParseError> ! none + mut named + diverge @ items shared, one shared
functions_named : &[Item] -> &str -> &mut Vec<&FnDecl> -> () ! diverge @ items shared, name shared, found shared
parameter_name : &FnDecl -> usize -> Option<String> ! none + mut named @ f shared, position shared
position_named : &FnDecl -> &str -> Option<usize> ! none + mut named @ f shared, label shared
is_plain : &str -> bool @ text shared
LabelUse.callee field
LabelUse.position field
LabelUse.label field
LabelUse.arg field
