# voltaic 2 signature sidecar — generated, do not edit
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
