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
hash vh1:bc7bc1cc23e4b873fc17ba06fb56f5e68a6debf1367ad5accdb6e82025d3683a Checked::granted
hash vh1:d1e917a771752fb65a00cf7b04d60e9e1ce08face0dd0bcbe1716a1589a63688 Checked::demanded
hash vh1:5a62d62e9fd320be4a0ce74eb3d92351de6a823ee6520670a64bd1c8e92b7608 Problem
hash vh1:05299bfb0e50ce655b72fe7b64033b4fbc14e5ff8faf9ee6366085ba543f1e1f Equation
hash vh1:0aec0e6b65a560154f21d727d2331b0e99353c12fe856feb9bb8e2805337367b Measure
hash vh1:103dce4b22a91b77f25169815e2f1789fe6b837ef967a63e53d1435b593580b5 Measure::instances
hash vh1:61501cbcfe9ee5e16dbdd3fe7413d5cab37981989e0c01ae573d654fd5119cf6 measures
hash vh1:04f68f61d9d48db7389f49022fdd301798e6a86a93d353655a2ffb1b4b3d771a Schema
hash vh1:3b8acabaf3f787070cad8cda3502b7a1a118227d12074d315e71ceae686410ed checked_types
hash vh1:ac251d592839cdc9a2ad5d64c76269cc67aed1e1ec0e867e679bae491c039a3f schema_of
