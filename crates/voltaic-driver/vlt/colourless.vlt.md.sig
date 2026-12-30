# voltaic interface 1.0 — generated, do not edit
edition 4.0
split : &mut Program -> &[Inferred] -> Vec<Unresolved> ! mut decl + mut ty + diverge @ program shared, definitions shared
row_table : &[Inferred] -> Vec<(String, Row)> @ definitions shared
candidates_of : &Program -> &[Inferred] -> &[(String, Row)] -> Vec<Candidate> @ program shared, definitions shared, rows shared
colour_parameters : &FnDecl -> &Inferred -> Vec<(usize, String)> @ f shared, definition shared
variable_of : &Inferred -> usize -> voltaic_lattice::EffectVariable @ definition shared, index owned
erasures : &FnDecl -> &Candidate -> &[(String, Row)] -> usize @ f shared, candidate shared, rows shared
plan_for : &Candidate -> &[String] -> &[(String, Row)] -> bool -> Plan @ candidate shared, names shared, rows shared, asynchronous owned
copy_of : &FnDecl -> &Candidate -> &[String] -> &[(String, Row)] -> bool -> (Copy, Vec<Site>, Vec<Span>) ! mut decl + mut ty @ f shared, candidate shared, names shared, rows shared, asynchronous owned
needs_of : &[Site] -> Vec<(String, bool)> @ sites shared
colour_site : &mut Expr -> &Plan -> () ! mut ? + mut name @ e shared, plan shared
owns : &Plan -> &Row -> bool @ plan shared, reached shared
called_at : &Expr -> Option<Span> ! none @ __vlt_a0 shared
bare : &Expr -> &Expr @ other owned
unawaited : &[Site] -> &[Span] -> Vec<Unresolved> @ sites shared, claimed shared
collision : &FnDecl -> Unresolved @ f shared
declared : &Program -> &str -> bool @ program shared, name shared
edges_of : &Candidate -> &[String] -> &[Site] -> Vec<(String, String, Span)> @ candidate shared, names shared, sites shared
recursions : &[Candidate] -> &[(String, String, Span)] -> Vec<Unresolved> ! diverge @ candidates shared, edges shared
reaches : &[(String, String, Span)] -> &str -> &str -> bool ! diverge @ edges shared, from shared, target shared
needed_copies : &Program -> &[Candidate] -> &[Copy] -> &[(String, bool)] -> Vec<(String, bool)> ! diverge @ program shared, candidates shared, made shared, roots shared
close : &mut Vec<(String, bool)> -> Vec<(String, bool)> -> &[Copy] -> () ! diverge @ needed shared, pending shared, made shared
replace : &mut Program -> &[Candidate] -> Vec<Copy> -> Vec<(String, bool)> -> () ! mut decl @ program shared, candidates shared, made shared, needed shared
SUFFIX : &str
Site.callee field
Site.span field
Site.generic field
Site.suspends field
Site.copied field
Plan.own field
Plan.params field
Plan.colourless field
Plan.generic field
Plan.concrete field
Plan.asynchronous field
Plan.sites field
Plan.claimed field
Plan.erased field
Candidate.name field
Candidate.at field
Candidate.params field
Candidate.generic field
Copy.name field
Copy.asynchronous field
Copy.decl field
Copy.needs field
hash vh1:d376b9730caa33b4b0330853d6f180cd22c8a5f0ff3bc348a63b76bbb02aecf0 SUFFIX
hash vh1:a2e5d54b60e2496b9e91c50119df39908b9db5d0405a262e546b73e5a526a791 Site
hash vh1:8c921a8c37b0e130d278edefec90ea900dc9948226dafb9fc8c9b9adc63258e8 Plan
hash vh1:062465c6b54b0c52ffc7e26bfba564179e4f83e5ce987c75e697f166fa8bc9d6 split
hash vh1:de98be628d940bfc0218872d65e35c9c148c60c511dbdd5b3840b81fc11049ed colour_site
