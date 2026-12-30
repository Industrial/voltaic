# voltaic interface 1.0 — generated, do not edit
edition 4.0
takes_unique : &str -> &str -> bool @ head shared, method shared
takes_unique_by : &str -> &str -> &Declarations -> bool @ head shared, method shared, known shared
last_segment : &str -> &str @ path owned
raise_std_receivers : &mut [Inferred] -> &Program -> &Declarations -> () ! mut at + mut pair @ definitions shared, program shared, known shared
inferred_receiver : &FnDecl -> bool @ f shared
mutates_field : &FnDecl -> &str -> &Program -> &Declarations -> &[(String, String)] -> bool ! mut at @ f shared, owner shared, program shared, known shared, imports shared
reached_head : &[String] -> &str -> &Declarations -> &[(String, String)] -> Option<String> ! none + mut at @ path shared, owner shared, known owned, imports owned
std_head : &str -> &Declarations -> &[(String, String)] -> Option<String> ! none @ name shared, known shared, imports shared
shadowed : &Program -> &Declarations -> &str -> &str -> bool @ program shared, known shared, head shared, method shared
implements_here : &Item -> &str -> &str -> bool @ item shared, head shared, method shared
names_method : &ClassMember -> &str -> bool @ __vlt_a0 shared, method shared
raise_one : &mut [Inferred] -> &str -> &str -> () ! mut pair @ definitions shared, name shared, owner shared
STD_ROOTS : &[&str]
PRELUDED : &[&str]
SEQUENCES : &[&str]
STD_UNIQUE : &[(&str, &[&str])]
STD_TRAIT_UNIQUE : &[(&str, &[&str])]
ITERATOR_WITNESS : (&str, &str)
hash vh1:d9bcdf52a49c0fedab303467c9e2db00de7bb763ef4c5ed3a9e1e9640fdd448f STD_ROOTS
hash vh1:52074b060a03621858dee6e893d0866c2237088fb3e5130f0b57a708b3646bc1 PRELUDED
hash vh1:6e3f1f62344c2d47186fa14b227ac0b1b747c5eee43591ceb0a43c66b2621517 SEQUENCES
hash vh1:8c189538f096cfa5a607d436f3240e985125a948b6e1877c5cf632175bb10c36 STD_UNIQUE
hash vh1:f0f431534ca93ec8cea64e146f6acb6d7eb115709e6fb315b3376e2e2c7565d8 STD_TRAIT_UNIQUE
hash vh1:6ebd7d7350a768a85f98175b97ff3c3d3685db2b2660c04d4feac0ec74b9a5c0 takes_unique
hash vh1:98ff9d08a889b37dc8defe012e1193191bb5560af00f589973012f7568ee5bbf takes_unique_by
hash vh1:1505d5949e64f86dfd1534cb2c212c824882b6dfc0192a16d1fc630c3496fc18 ITERATOR_WITNESS
hash vh1:9db39547efb4e74f64046868bfe022784f1679f72302cd9d99d4def869809dda raise_std_receivers
