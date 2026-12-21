# voltaic 2 signature sidecar — generated, do not edit
through : Vec<(Span, Vec<Option<String>>)> -> &Program -> &[(String, String)] -> &[(String, String)] -> Vec<(Span, Vec<Option<String>>)> @ sites owned, program shared, implements shared, declared shared
behind : &str -> &Program -> &[(String, String)] -> &[(String, String)] -> &[(String, String)] -> String @ constructor shared, program shared, implements shared, declared shared, imports shared
names : &str -> &str -> &Program -> &[(String, String)] -> bool @ path owned, name shared, program shared, imports shared
same : &str -> &str -> bool @ left shared, right shared
family_of : &str -> &str @ path owned
head_of : &str -> &str @ path owned
last_of : &str -> &str @ path owned
declares : &Program -> &str -> bool @ program shared, name shared
declared_name : &Item -> Option<&str> ! none @ __vlt_a0 shared
STANDARD : &[&str]
