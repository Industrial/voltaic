# voltaic 2 signature sidecar — generated, do not edit
check : &Program -> Vec<Unresolved> ! none + diverge @ program shared
gather : &mut Vec<(String, bool)> -> &[Item] -> () ! diverge @ found shared, items shared
single_field : &DataDecl -> Option<String> ! none @ d shared
referable : &DataDecl -> bool @ d shared
width : &ConstructorFields -> usize @ __vlt_a0 shared
shape_of : &DataDecl -> String @ d shared
refusal : Span -> String -> &str -> Unresolved @ span owned, shown owned, help shared
walk : &mut Vec<Unresolved> -> &[(String, bool)] -> &[Item] -> () ! none + diverge @ found shared, wrappers shared, items shared
check_one : &mut Vec<Unresolved> -> &[(String, bool)] -> &Item -> &Trivia -> (Vec<String>, Vec<String>) -> () ! none @ found shared, wrappers shared, item shared, t shared, parts shared
