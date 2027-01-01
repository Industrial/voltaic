# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:3ebf8ef3844c74cb4ad2d6034703e7a0983b00bd935cec6101f7254bd5bfc1b2 STANDARD
hash vh1:8a2dd902c7ecffe208d5b2370855cd22d4ef4c34d1a0341f0032e7da0514eae0 through
hash vh1:4e7f2ca46a8b32850a5f35226419267e380596e05c5b3f893d1bf7e80270eb10 behind
hash vh1:d44d61ae1b96e5824a9e2e4815cd2c5270d1862662e72670d9b61f5ad88beb8e same
hash vh1:b56149d6d3698008346100134c24e0358d1bc3e6c8f4f076e8c48b97c79359a2 last_of
