# voltaic 2 signature sidecar — generated, do not edit
bump_word : Bump -> &str @ bump shared
bump_of : &str -> Option<Bump> ! none @ text shared
finding : Bump -> &str -> &str -> &str -> &str -> &str -> Finding @ bump owned, rule owned, file shared, name shared, was shared, now shared
verdict : &[Finding] -> Bump @ found shared
compare_sets : &[(String, Interface)] -> &[(String, Interface)] -> Result<Vec<Finding>, String> ! fail String + mut count + mut depth + mut i + mut less + mut more + diverge @ before shared, after shared
compare_interfaces : &str -> &Interface -> &Interface -> Vec<Finding> ! mut count + mut depth + mut i + mut less + mut more + diverge @ file shared, was shared, now shared
judgements : &str -> &Interface -> &Interface -> Vec<Finding> ! mut count + mut depth + mut i + mut less + mut more + diverge @ file shared, was shared, now shared
judgement_changes : &str -> &str -> &str -> &str -> Vec<Finding> ! mut count + mut depth + mut i + mut less + mut more + diverge @ file shared, name shared, before shared, after shared
mode_rank : &str -> u8 @ mode shared
arity : &str -> usize ! mut count + mut depth + mut i + diverge @ text shared
members : &str -> &Interface -> &Interface -> Vec<Finding> @ file shared, was shared, now shared
kind_of : bool -> &str @ is_field shared
variants : &str -> &Interface -> &Interface -> Vec<Finding> @ file shared, was shared, now shared
instances : &str -> &Interface -> &Interface -> Vec<Finding> @ file shared, was shared, now shared
requirements : &str -> &Interface -> &Interface -> Vec<Finding> @ file shared, was shared, now shared
refinements : &str -> &Interface -> &Interface -> Vec<Finding> @ file shared, was shared, now shared
spaced : &str -> String @ text shared
contracts : &str -> &Interface -> &Interface -> Vec<Finding> @ file shared, was shared, now shared
markers : &str -> &str -> &[String] -> &[String] -> Vec<Finding> @ file shared, marker shared, was shared, now shared
hashes : &str -> &Interface -> &Interface -> Vec<Finding> @ file shared, was shared, now shared
Finding.bump field
Finding.rule field
Finding.file field
Finding.name field
Finding.was field
Finding.now field
