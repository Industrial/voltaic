# voltaic 2 signature sidecar — generated, do not edit
plus : Term -> &Term -> Term @ it shared, other shared
scaled : Term -> i64 -> Term @ it shared, factor shared
minus : Term -> &Term -> Term @ it shared, other shared
is_constant : Term -> bool @ it shared
mentions : Term -> Vec<&String> ! diverge @ it shared
literal : i64 -> Term @ constant owned
variable : &str -> Term @ name shared
length_of : &str -> Term @ name shared
fmt : Term -> &mut Formatter<'_> -> Result @ it shared, f shared
label : Comparison -> &str @ it shared
negated : Comparison -> Comparison ! diverge @ it shared
negated : Predicate -> Predicate ! diverge @ it shared
mentions : Predicate -> Vec<String> ! diverge @ it shared
collect_mentions : Predicate -> &mut Vec<String> -> () ! diverge @ it shared, out shared
always : Predicate
never : Predicate
compare : Term -> Comparison -> Term -> Predicate @ left owned, op owned, right owned
fmt : Predicate -> &mut Formatter<'_> -> Result @ it shared, f shared
conjunct : &Predicate -> String @ p shared
LEN : &str
Term.weights field
Term.constant field
Term.plus method
Term.scaled method
Term.minus method
Term.is_constant method
Term.mentions method
Term.literal method
Term.variable method
Term.length_of method
Term.fmt method
Comparison.label method
Comparison.negated method
Predicate.left field
Predicate.op field
Predicate.right field
Predicate.0 field
Predicate.negated method
Predicate.mentions method
Predicate.collect_mentions method
Predicate.always method
Predicate.never method
Predicate.compare method
Predicate.fmt method
