# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
derefs : &Ty -> &Ty -> bool @ left shared, right shared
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
hash vh1:ea6318c9f4a4084ce5f80d478043e90e91a2d5e0ff63a132bfb4e1fe1c306352 MAX_ROUNDS
hash vh1:535221c4a593c55a9cfa033d9886aa67bbe4ce65c18911d1ca94549f0160e6cc Failure
hash vh1:e24c343cd160ec77c235ecd79ed2cc43c3d91f6147782ba1e7b86f7d253c9272 Outcome
hash vh1:c90fe28f716b0acf31c0b45a3eaa4452bd6933cd5a54f955f70ad10a7a927ba3 Outcome::resolved
hash vh1:b171cf23411d7f5533510a41164e974ff7b5051a9699a5d3b36798f78c3e2146 Outcome::contradictions
hash vh1:f557a44d2e23c7770d619ffafa697f281d81b9d021bed0ee94277ee29929ca66 Outcome::is_solved
hash vh1:0d4c51edb136486843d362237fd5e5aff8b6ac08613f1d78ec8227e6dc384dde solve
hash vh1:f8d5e2f5aa56ae16a9c85bd3b9d41154a7aa06cc64514e472d5775b176b5a3cf solve_with
hash vh1:ec14d55382361cd4c08fd64f498bbc6dcaa42bd7cfb328b87329ee4c8f4b3f0e borrowed_numeric
hash vh1:3fb89970cca643c92d1a89e5253cdfd1e92cc8e540cbb8419e757fbefd10226c NUMERIC
hash vh1:380940a092aee0a0b7179ff2fb5a91a0131d7aa49aadf66f9191b6fea806baa3 receiver_owner
hash vh1:fa117defa9108a2a1d974359529fec4510b5e2b9c291185243fd7e6616a7cdeb receivers
hash vh1:c1289354568e9cbe4070d0126bb2aca1a0e737e37c2526719eb761dc1d89f529 owner_of
hash vh1:5247679a72d0490a421cddb007decd0e44c66a81c81257dc20f2a1f7cf1488f4 is_contradiction
hash vh1:f84c529734295fb472455029b887ad1f18eb8d4d1c67eb18f3f4c61fb5e3cafd arrow_of
