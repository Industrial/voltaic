# voltaic 2 signature sidecar — generated, do not edit
minus : &Term -> Term -> Term @ other shared, self shared
is_constant : Term -> bool @ self shared
mentions : Term -> Vec<&String> @ self shared
literal : i64 -> Term @ constant owned
variable : &str -> Term @ name shared
length_of : &str -> Term @ name shared
plus : &Term -> Term -> Term @ other shared, self shared
scaled : i64 -> Term -> Term @ factor shared, self shared
fmt : Term -> &mut Formatter<'_> -> Result @ self shared, f shared
label : Comparison -> &str @ self shared
negated : Comparison -> Comparison @ self shared
negated : Predicate -> Predicate @ self shared
mentions : Predicate -> Vec<String> @ self shared
collect_mentions : &mut Vec<String> -> Predicate -> () @ out shared, self shared
always : Predicate
never : Predicate
compare : Term -> Comparison -> Term -> Predicate @ left owned, op owned, right owned
fmt : Predicate -> &mut Formatter<'_> -> Result @ self shared, f shared
LEN : &str
Term.weights field
Term.constant field
Term.minus method
Term.is_constant method
Term.mentions method
Term.literal method
Term.variable method
Term.length_of method
Term.plus method
Term.scaled method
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
