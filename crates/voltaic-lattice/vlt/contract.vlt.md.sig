# voltaic interface 1.0 — generated, do not edit
edition 4.0
granted : Checked -> &str -> Predicate @ it shared, binder shared
demanded : Checked -> &str -> Predicate @ it shared, name owned
ranged : Measure -> Term -> &mut Vec<Predicate> -> () @ it shared, subject shared, found shared
instances : Measure -> &[Predicate] -> Vec<Predicate> @ it shared, among shared
measures : &Program -> Vec<(String, Result<Measure, Problem>)> @ program owned
measure_of : &FnDecl -> &Program -> Result<Measure, Problem> ! fail Problem @ f shared, program shared
data_named : &Program -> &str -> Option<&DataDecl> ! none @ program shared, name shared
equation_of : &str -> &Clause -> &DataDecl -> bool -> &str -> Result<Equation, Problem> ! fail Problem + none @ name shared, clause shared, d shared, boolean shared, kind shared
constructor_of : &Pattern -> Option<(String, Vec<String>)> ! none @ pattern shared
field_count : &Constructor -> Option<usize> ! none @ constructor shared
body_of : &str -> &Expr -> bool -> &str -> Result<Term, Problem> ! fail Problem @ name shared, e shared, boolean shared, kind owned
stray_in : &str -> &Term -> &[String] -> Option<String> ! none @ name shared, body shared, fields shared
sub_term : &Term -> &[String] -> bool @ arg shared, fields shared
checked_types : &Program -> Vec<Result<Checked, Problem>> @ program shared
checked_type : &DataDecl -> &Program -> Option<Result<Checked, Problem>> ! none @ d shared, program shared
ranged_check : &DataDecl -> Option<Checked> ! none @ d shared
single_field : &DataDecl -> bool @ d shared
problem : String -> Span -> bool -> Problem @ message owned, span owned, fragment owned
checker : &Program -> &str -> Option<&FnDecl> ! none @ program shared, check shared
inherent : &InstanceDecl -> &str -> Option<&FnDecl> ! none @ block shared, check shared
qualified : &FnDecl -> String @ f shared
returns_checked : &Signature -> &str -> bool @ sig shared, name shared
renamed : &Predicate -> &str -> &str -> Predicate @ predicate shared, from shared, to shared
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
Equation.constructor field
Equation.fields field
Equation.body field
Measure.name field
Measure.equations field
Measure.span field
Measure.kind field
Measure.ranged method
Measure.instances method
Schema.keywords field
Schema.unmapped field
hash vh1:216d46bf228bd503f1d84af62834642f9a79acb6bb027208cb76045958d7aba9 SUBJECT
hash vh1:5cc2973bc45f1afc2958724a6f4a55043e991dacc9e3efcf88b9454b867da458 Checked
hash vh1:77e135d2b42531bf068b74ea0443335ecb9bf281173c42deade0ae08960b7641 Checked::granted
hash vh1:bb8c9867158b085014fe8a5b76e9e2bea65805c449c0b25c05e652c42506ac22 Checked::demanded
hash vh1:5a62d62e9fd320be4a0ce74eb3d92351de6a823ee6520670a64bd1c8e92b7608 Problem
hash vh1:05299bfb0e50ce655b72fe7b64033b4fbc14e5ff8faf9ee6366085ba543f1e1f Equation
hash vh1:0aec0e6b65a560154f21d727d2331b0e99353c12fe856feb9bb8e2805337367b Measure
hash vh1:d65272c0aee1e03c5d6fcee881b1e453472de4240d105626bb113502be74bc13 Measure::instances
hash vh1:433f413916b91cf499d20a7c004f62d56325b9d639aad6b53f436a53126349bc measures
hash vh1:04f68f61d9d48db7389f49022fdd301798e6a86a93d353655a2ffb1b4b3d771a Schema
hash vh1:85f53834c4d835677fa6d1e0c8aa0d9bc1d4b08e6fdc9fcfa71972780f00579b checked_types
hash vh1:1a79760078dadbeb451f19e557f8a9414e2be89090e7fb28e1cde3c92853aa5f schema_of
