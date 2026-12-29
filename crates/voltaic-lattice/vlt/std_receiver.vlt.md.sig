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
hash vh1:44e45dc5770f9eb36578f6219fb78dd24e758c37059d20b471cd4fd30204b578 STD_UNIQUE
hash vh1:f0f431534ca93ec8cea64e146f6acb6d7eb115709e6fb315b3376e2e2c7565d8 STD_TRAIT_UNIQUE
hash vh1:0e22cc7b44b199e6767a67bc2788ca738ad17e12ea1510c7e2fddf5e9ba601cc takes_unique
hash vh1:8fb60e541acbc13d275ade452463f8f2d7fbfd4a2124c9ce4a08b8d9006a26f1 takes_unique_by
hash vh1:1505d5949e64f86dfd1534cb2c212c824882b6dfc0192a16d1fc630c3496fc18 ITERATOR_WITNESS
hash vh1:da9b3c2092cec38de5467f77d749662266a7ee7ca759d9bd500a2da060238851 raise_std_receivers
