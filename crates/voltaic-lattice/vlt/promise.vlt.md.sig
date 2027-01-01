# voltaic interface 1.0 — generated, do not edit
edition 4.0
at_call : Ensured -> &str -> &[Expr] -> Option<Predicate> ! none @ it shared, binder shared, args shared
ensured_of : &FnDecl -> Option<Ensured> ! none + diverge @ f shared
promise_kinds : &FnDecl -> Vec<(String, String)> @ f shared
plain : &Predicate -> bool @ p shared
ensured_in : &Program -> Vec<Ensured> ! diverge @ program shared
ensured_published : &Sidecar -> Vec<Ensured> ! mut known @ sidecar shared
read_linear : &str -> Option<Predicate> ! none + mut at + mut op + mut total @ text shared
comparison_of : &str -> Option<Comparison> ! none @ __vlt_a0 shared
linear_term : &[&str] -> Option<Term> ! none + mut total @ words shared
linear_part : &[&str] -> Option<Term> ! none @ words shared
plain_name : &str -> bool @ word shared
named : &Term -> Option<String> ! none @ term shared
modelled : &Expr -> Option<Term> ! none @ e shared
promise_of : &FnDecl -> Option<Result<Promise, Problem>> ! none + diverge @ f owned
is_checked : &FnDecl -> bool @ f shared
checks_at_run_time : &FnDecl -> bool @ f shared
mention_root : &str -> String @ mention shared
parameter_at : &FnDecl -> &str -> Option<usize> ! none @ f shared, name shared
mutable_at : &FnDecl -> usize -> bool @ f shared, at shared
refused : String -> Span -> Problem @ message owned, span owned
stated_contracts : &Program -> Vec<Stated> ! diverge @ program shared
stated : &FnDecl -> bool -> &Predicate -> &mut Vec<Stated> -> () ! diverge @ f shared, ensures owned, predicate shared, found shared
conjuncts : &Predicate -> Vec<String> ! diverge @ predicate shared
RESULT : &str
Promise.function field
Promise.predicate field
Promise.span field
Promise.checked field
Stated.function field
Stated.ensures field
Stated.predicate field
Ensured.function field
Ensured.arity field
Ensured.names field
Ensured.predicate field
Ensured.at_call method
hash vh1:d0fe0cacfa161ac8d58ec5bc90ddc99efd22c00137b13a33b25c2d913cca5bbb RESULT
hash vh1:af3a62ab60a5610a41766cb3f7f9927fb96a23f3314aadef889e1b0365dbdcaf Promise
hash vh1:f4d49ad569b4182215afa0060e7eaf178560b3f199be60bb0d03779462524b0e Stated
hash vh1:681725fd1ee09c9d3bb13632fc41ef5679d8b996f942a2bf3e70773ff229bc57 Ensured
hash vh1:fcc122db051655c3945a59cbf0f3757bff7297fea7bad37a67625dfd8a5eea7e Ensured::at_call
hash vh1:258360e7cf7f2a7136d7a7c1f5d32481eaf8c9947a9543886fdd7e721aaebb1a ensured_of
hash vh1:db31618e6b3a8b6aef82e568ef02841a1baae1343c80d57acf2f1dce45931107 ensured_in
hash vh1:bad5a47ca8d4e85afcc076066b5c3bf64a109ad6e9d9bbe2d8f72f83c77410d2 ensured_published
hash vh1:be89a950e33d10af607453fffe99367251d1ca7f4218e9adf97f3b7b5a904272 read_linear
hash vh1:2a15da48e06a4c1c92a6b7f997462888f10575c508863463e3eb4799a95d54df promise_of
hash vh1:6af683db7452e011309365a1e10eb8d2a262957fb12b7594e50d81d472a2f09e is_checked
hash vh1:c28ec3238bed4e6139950956128eed0ba9931c5a02de191805c836fc4c0e6b8a checks_at_run_time
hash vh1:3230f802ec4c85d61bb7d92797709f6726a59e2a5ff2f8d2e2d2613fcc0e28a7 mention_root
hash vh1:6e5f12b9703aaf740c885b5d41c4ba1d504cbede917bbd3a4e9919a586913b87 parameter_at
hash vh1:ab29b4fa70a8728cf0466326c24861c33fbd08554c946bb1347a454d2364c47e stated_contracts
