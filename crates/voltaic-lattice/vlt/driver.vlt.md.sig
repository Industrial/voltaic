# voltaic 2 signature sidecar — generated, do not edit
resolved : Outcome -> &Ty -> Ty @ it shared, t owned
contradictions : Outcome -> &Store -> Vec<&Failure> @ it shared, store shared
is_solved : Outcome -> bool @ it shared
solve : &Store -> Outcome ! mut built + mut changed + mut cursor + mut deferred + mut failures + mut release + mut rounds + mut settle + mut waiting + diverge @ store shared
solve_with : &Store -> &crate::declarations::Declarations -> Outcome ! mut built + mut changed + mut cursor + mut deferred + mut failures + mut release + mut rounds + mut settle + mut waiting + diverge @ store shared, known shared
grounded : &Store -> &Substitution -> Vec<crate::instantiation::Instantiation> @ store shared, subst shared
is_call : &Store -> usize -> bool @ store shared, at shared
is_arithmetic : &Store -> usize -> bool @ store shared, at shared
apply : usize -> &crate::constraint::Constraint -> &crate::declarations::Declarations -> (bool, bool) -> &mut Substitution -> &mut Vec<Failure> -> &mut Vec<usize> -> () ! mut built + mut cursor + mut waiting + diverge @ at owned, c shared, known shared, phase shared, subst shared, failures shared, deferred shared
merged : Substitution -> &mut Substitution -> () @ local shared, subst shared
type_arguments : &Ty -> Vec<Ty> ! diverge @ t shared
beneath : &Ty -> Option<Ty> ! none @ t shared
borrowed_numeric : &Ty -> bool @ t shared
pending : &Ty -> bool @ t shared
holds_shape : &Ty -> &Ty -> bool @ resolved shared, shape shared
tuple_element : &Ty -> &str -> bool -> Option<Ty> ! none + diverge @ resolved shared, field shared, bound shared
is_tuple : &Ty -> bool @ __vlt_a0 shared
receiver_owner : &Store -> &Outcome -> Span -> Option<String> ! none + diverge @ store shared, outcome shared, at shared
receivers : &Store -> &Outcome -> Vec<(Span, String)> ! diverge @ store shared, outcome shared
owner_of : &Ty -> Option<String> ! none + diverge @ resolved shared
declared_conflict : &crate::declarations::Declarations -> &Mismatch -> bool @ known shared, m shared
keep_spine : &Ty -> &[Ty] -> &Ty -> &mut Substitution -> () ! mut cursor @ callee shared, args shared, result shared, subst shared
lent_arguments : &Ty -> &[Ty] -> &crate::declarations::Declarations -> bool -> &Substitution -> (Vec<Ty>, bool) ! mut cursor + mut waiting @ callee shared, args shared, known shared, release shared, subst shared
lent_by : &Ty -> &Ty -> Option<String> ! none @ wanted shared, seen shared
refers : &Ty -> Option<(String, String)> ! none @ wanted shared
is_contradiction : &Store -> &Failure -> bool @ store shared, failure shared
arrow_of : &[Ty] -> &Ty -> Ty ! mut built @ args shared, result shared
MAX_ROUNDS : u32
NUMERIC : [&str; 14]
Failure.at field
Failure.mismatch field
Outcome.substitution field
Outcome.failures field
Outcome.rounds field
Outcome.deferred field
Outcome.instantiations field
Outcome.resolved method
Outcome.contradictions method
Outcome.is_solved method
