# voltaic 2 signature sidecar — generated, do not edit
is_solved : Outcome -> bool @ self shared
resolved : &Ty -> Outcome -> Ty @ t owned, self shared
contradictions : &Store -> Outcome -> Vec<&Failure> @ store shared, self shared
solve : &Store -> Outcome ! mut built + mut changed + mut deferred + mut failures + mut rounds + mut settle @ store owned
solve_with : &Store -> &crate::declarations::Declarations -> Outcome ! mut built + mut changed + mut deferred + mut failures + mut rounds + mut settle @ store shared, known shared
grounded : &Store -> &Substitution -> Vec<crate::instantiation::Instantiation> @ store shared, subst shared
is_arithmetic : &Store -> usize -> bool @ store shared, at shared
apply : usize -> &crate::constraint::Constraint -> &crate::declarations::Declarations -> bool -> &mut Substitution -> &mut Vec<Failure> -> &mut Vec<usize> -> () ! mut built @ at owned, c shared, known shared, settle shared, subst shared, failures shared, deferred shared
beneath : &Ty -> Option<Ty> ! none @ t shared
borrowed_numeric : &Ty -> bool @ t shared
pending : &Ty -> bool @ t shared
holds_shape : &Ty -> &Ty -> bool @ resolved shared, shape shared
tuple_element : &Ty -> &str -> bool -> Option<Ty> ! none @ resolved shared, field shared, bound shared
is_tuple : &Ty -> bool @ __vlt_a0 shared
receiver_owner : &Store -> &Outcome -> Span -> Option<String> ! none @ store shared, outcome shared, at shared
owner_of : &Ty -> Option<String> ! none @ resolved shared
is_contradiction : &Store -> &Failure -> bool @ store shared, failure shared
arrow_of : &[Ty] -> &Ty -> Ty ! mut built @ args shared, result shared
MAX_ROUNDS : u32
Failure.at field
Failure.mismatch field
Outcome.substitution field
Outcome.failures field
Outcome.rounds field
Outcome.deferred field
Outcome.instantiations field
Outcome.is_solved method
Outcome.resolved method
Outcome.contradictions method
