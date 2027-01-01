# voltaic interface 1.0 — generated, do not edit
edition 4.0
bump_word : Bump -> &str @ bump shared
bump_of : &str -> Option<Bump> ! none @ text shared
finding : Bump -> &str -> &str -> &str -> &str -> &str -> Finding @ bump owned, rule owned, file shared, name shared, was shared, now shared
verdict : &[Finding] -> Bump @ found shared
compare_sets : &[(String, Interface)] -> &[(String, Interface)] -> Result<Vec<Finding>, String> ! fail String @ before shared, after shared
side : &[(String, Interface)] -> &Interface -> &str -> &Interface @ interfaces shared, empty owned, file shared
across : &Interface -> &Interface -> &str -> Option<String> ! none @ was shared, now shared, file shared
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
Bump.Nothing variant 0
Bump.Patch variant 0
Bump.Minor variant 0
Bump.Major variant 0
hash vh1:2411dd2d43315792973ac5ac01e91260e0e42faa96a903369e2347c2b2278b8c Bump
hash vh1:829e05ea2b238122100891736891b2893c93ea594dfec51209ae0269f697a820 bump_word
hash vh1:762853df42304af3fb7b1185fd491db556d5985c0a1b498c5d0b69317b193cc3 bump_of
hash vh1:cab1ebdc9d4daa74efcbc9c58b4621512f374ba471a1a8320f4709584eda2050 Finding
hash vh1:d358eadb00ae5cf2b81ce9315f2df544cec20f08e306a06e2d1c1513af86707b finding
hash vh1:42d850c914f292b98f0523b0f767b51cade711717edede9f643582117364b25b verdict
hash vh1:64fa488853c4c7964ba64a216ed3299c65b51fde024c7297f384556a7488737f compare_sets
hash vh1:2f38f4337eba42ef919a37e59aca07c9051c272faba037c084daa8eef8948dc8 compare_interfaces
hash vh1:b6dda4fea345dd29b6d78b0c2bf8f641ad3149a90e6b9dc062a6cd44bbe9d698 arity
