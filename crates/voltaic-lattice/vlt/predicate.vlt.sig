# voltaic 2 signature sidecar — generated, do not edit
collect_functions : Application -> &mut Vec<(String, usize)> -> () ! diverge @ it shared, out shared
fmt : Application -> &mut Formatter<'_> -> Result @ it shared, f shared
plus : Term -> &Term -> Term @ it shared, other shared
scaled : Term -> i64 -> Term @ it shared, factor shared
minus : Term -> &Term -> Term @ it shared, other shared
is_constant : Term -> bool @ it shared
mentions : Term -> Vec<&String> ! diverge @ it shared
functions : Term -> Vec<(String, usize)> ! diverge @ it shared
collect_functions : Term -> &mut Vec<(String, usize)> -> () ! diverge @ it shared, out shared
collect_applications : Term -> &mut Vec<Application> -> () ! diverge @ it shared, out shared
substituted : Term -> &BTreeMap<String, Term> -> Term ! mut out + diverge @ it shared, map shared
literal : i64 -> Term @ constant owned
variable : &str -> Term @ name shared
length_of : &str -> Term @ name shared
application : &str -> Vec<Term> -> Term @ function shared, args owned
fmt : Term -> &mut Formatter<'_> -> Result @ it shared, f shared
label : Comparison -> &str @ it shared
negated : Comparison -> Comparison ! diverge @ it shared
negated : Predicate -> Predicate ! diverge @ it shared
mentions : Predicate -> Vec<String> ! diverge @ it shared
functions : Predicate -> Vec<(String, usize)> ! diverge @ it shared
collect_functions : Predicate -> &mut Vec<(String, usize)> -> () ! diverge @ it shared, out shared
applications : Predicate -> Vec<Application> ! diverge @ it shared
collect_applications : Predicate -> &mut Vec<Application> -> () ! diverge @ it shared, out shared
substituted : Predicate -> &BTreeMap<String, Term> -> Predicate ! mut out + diverge @ it shared, map owned
collect_mentions : Predicate -> &mut Vec<String> -> () ! diverge @ it shared, out shared
always : Predicate
never : Predicate
compare : Term -> Comparison -> Term -> Predicate @ left owned, op owned, right owned
fmt : Predicate -> &mut Formatter<'_> -> Result @ it shared, f shared
conjunct : &Predicate -> String @ p shared
LEN : &str
Application.function field
Application.args field
Application.collect_functions method
Application.fmt method
Term.weights field
Term.applied field
Term.constant field
Term.plus method
Term.scaled method
Term.minus method
Term.is_constant method
Term.mentions method
Term.functions method
Term.collect_functions method
Term.collect_applications method
Term.substituted method
Term.literal method
Term.variable method
Term.length_of method
Term.application method
Term.fmt method
Comparison.label method
Comparison.negated method
Predicate.left field
Predicate.op field
Predicate.right field
Predicate.0 field
Predicate.negated method
Predicate.mentions method
Predicate.functions method
Predicate.collect_functions method
Predicate.applications method
Predicate.collect_applications method
Predicate.substituted method
Predicate.collect_mentions method
Predicate.always method
Predicate.never method
Predicate.compare method
Predicate.fmt method
