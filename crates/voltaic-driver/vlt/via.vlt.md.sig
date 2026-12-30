# voltaic interface 1.0 — generated, do not edit
edition 4.0
check : &Program -> Vec<Unresolved> ! diverge @ program shared
gather : &mut Vec<(String, bool)> -> &[Item] -> () ! diverge @ found shared, items shared
single_field : &DataDecl -> Option<String> ! none @ d shared
referable : &DataDecl -> bool @ d shared
width : &ConstructorFields -> usize @ __vlt_a0 shared
shape_of : &DataDecl -> String @ d shared
refusal : Span -> String -> &str -> Unresolved @ span owned, shown owned, help shared
walk : &mut Vec<Unresolved> -> &[(String, bool)] -> &[Item] -> () ! diverge @ found shared, wrappers shared, items shared
check_one : &mut Vec<Unresolved> -> &[(String, bool)] -> &Item -> &Trivia -> (Vec<String>, Vec<String>) -> () @ found shared, wrappers shared, item shared, t shared, parts shared
hash vh1:581ccb30a2fc4be3a12159b49359b7b37ac3dd696c6f3fdecf0c5fc07ee5eccb check
