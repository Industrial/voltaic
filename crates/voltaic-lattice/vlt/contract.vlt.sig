# voltaic 2 signature sidecar — generated, do not edit
granted : Checked -> &str -> Predicate ! mut out + diverge @ it shared, binder shared
demanded : Checked -> &str -> Predicate ! mut out + diverge @ it shared, name owned
checked_types : &Program -> Vec<Result<Checked, Problem>> @ program shared
checked_type : &DataDecl -> &Program -> Option<Result<Checked, Problem>> ! none @ d shared, program shared
ranged_check : &DataDecl -> Option<Checked> ! none @ d shared
single_field : &DataDecl -> bool @ d shared
problem : String -> Span -> bool -> Problem @ message owned, span owned, fragment owned
checker : &Program -> &str -> Option<&FnDecl> ! none @ program shared, check shared
inherent : &InstanceDecl -> &str -> Option<&FnDecl> ! none @ block shared, check shared
qualified : &FnDecl -> String @ f shared
returns_checked : &Signature -> &str -> bool @ sig shared, name shared
renamed : &Predicate -> &str -> &str -> Predicate ! mut out + diverge @ predicate shared, from owned, to owned
renamed_term : &Term -> &str -> &str -> Term ! mut out @ term shared, from shared, to shared
schema_of : &Predicate -> &str -> Schema ! diverge @ predicate shared, subject shared
collect_schema : &Predicate -> &str -> &mut Schema -> () ! diverge @ predicate shared, subject shared, out shared
bound : &Predicate -> &str -> Option<(String, i64)> ! none @ predicate shared, subject shared
keyword_of : Comparison -> i64 -> &str -> &str -> &str -> &str -> Option<(String, i64)> ! none @ relation shared, value owned, least shared, above shared, most shared, below shared
mirrored : Comparison -> Comparison @ other owned
SUBJECT : &str
Checked.type_name field
Checked.constructor field
Checked.check field
Checked.predicate field
Checked.span field
Checked.ranged field
Checked.granted method
Checked.demanded method
Problem.message field
Problem.span field
Problem.fragment field
Schema.keywords field
Schema.unmapped field
