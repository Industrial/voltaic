# voltaic 2 signature sidecar — generated, do not edit
collect_functions : Application -> &mut Vec<(String, usize)> -> () ! diverge @ it shared, out shared
orphaned : Application -> Vec<Fit> ! diverge @ it shared
fmt : Application -> &mut Formatter<'_> -> Result @ it shared, f shared
integer_kind : &str -> bool @ text shared
described : Fit -> String @ it shared
plus : Term -> &Term -> Term ! diverge @ it shared, other shared
scaled : Term -> i64 -> Term ! diverge @ it shared, factor shared
with_fits : Term -> &BTreeSet<Fit> -> Term @ it shared, more shared
fitting : Term -> &str -> Term ! diverge @ it shared, kind shared
trusted : Term -> Term ! diverge @ it shared
kind_in : Term -> &[(String, String)] -> Option<String> ! none @ it shared, env shared
typed : Term -> &[(String, String)] -> &str -> Term ! diverge @ it shared, env shared, fallback shared
all_fits : Term -> Vec<Fit> ! diverge @ it shared
minus : Term -> &Term -> Term ! diverge @ it shared, other shared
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
collect_words : Bits -> &mut Vec<String> -> () @ it shared, out shared
substituted : Bits -> &BTreeMap<String, Term> -> Bits ! mut out + diverge @ it shared, map owned
of_term : &Term -> Bits @ term shared
fmt : Bits -> &mut Formatter<'_> -> Result @ it shared, f shared
negated : Predicate -> Predicate ! diverge @ it shared
typed : Predicate -> &[(String, String)] -> Predicate ! diverge @ it shared, env owned
trusted : Predicate -> Predicate ! diverge @ it shared
fits : Predicate -> Vec<Fit> ! diverge @ it shared
collect_fits : Predicate -> &mut Vec<Fit> -> () ! diverge @ it shared, out shared
is_bitwise : Predicate -> bool ! diverge @ it shared
is_arithmetic : Predicate -> bool ! diverge @ it shared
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
UNRESOLVED : &str
Application.function field
Application.args field
Application.collect_functions method
Application.orphaned method
Application.fmt method
Fit.term field
Fit.kind field
Fit.described method
Term.weights field
Term.applied field
Term.constant field
Term.fits field
Term.plus method
Term.scaled method
Term.with_fits method
Term.fitting method
Term.trusted method
Term.kind_in method
Term.typed method
Term.all_fits method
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
Bits.0 field
Bits.op field
Bits.left field
Bits.right field
Bits.collect_words method
Bits.substituted method
Bits.of_term method
Bits.fmt method
Predicate.left field
Predicate.op field
Predicate.right field
Predicate.0 field
Predicate.negated method
Predicate.typed method
Predicate.trusted method
Predicate.fits method
Predicate.collect_fits method
Predicate.is_bitwise method
Predicate.is_arithmetic method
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
