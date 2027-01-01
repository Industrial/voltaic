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
PEEKABLE : &str
hash vh1:d9bcdf52a49c0fedab303467c9e2db00de7bb763ef4c5ed3a9e1e9640fdd448f STD_ROOTS
hash vh1:52074b060a03621858dee6e893d0866c2237088fb3e5130f0b57a708b3646bc1 PRELUDED
hash vh1:6e3f1f62344c2d47186fa14b227ac0b1b747c5eee43591ceb0a43c66b2621517 SEQUENCES
hash vh1:176ceb21951a1317c750574f5944dbce94375745f2b036d0f3fc2ab689b45216 STD_UNIQUE
hash vh1:f0f431534ca93ec8cea64e146f6acb6d7eb115709e6fb315b3376e2e2c7565d8 STD_TRAIT_UNIQUE
hash vh1:b92d962388ad1c9798f593be52263f818ea0d2b1a11a55e07760c56240e2bac8 takes_unique
hash vh1:ce129d4fe2435eab3c6fec43596a7a4e98bd45c951b87627b6ae160d5ab6e8a6 takes_unique_by
hash vh1:1505d5949e64f86dfd1534cb2c212c824882b6dfc0192a16d1fc630c3496fc18 ITERATOR_WITNESS
hash vh1:64124aabce9e8bf0f50c2c1ebed703c9c484e25046e1dcd96f28f8f17b94ebeb PEEKABLE
hash vh1:def174441c53c3d3c6eb4632b1ced29e5dddc7b217097501371b055b24e41bab raise_std_receivers
