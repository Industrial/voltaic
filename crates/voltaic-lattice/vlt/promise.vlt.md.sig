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
hash vh1:5fa1d339d6b23812f35077d28fb4d65d00ed1e88969422422b4fe5e78bbfa510 Ensured::at_call
hash vh1:b9589b892383281a48db82b6ff964ba5ec3962ed06099f4c7909e4e78fd82f6a ensured_of
hash vh1:e1333bb5f6bea80753e34a7b57615eab71fead0859741059e185f114471c4005 ensured_in
hash vh1:b05aac18152c61da15cff39c81c8d694cef21d451fe756a5c8401ecbf649a012 ensured_published
hash vh1:51fe1202160edbf33b18137d983c72609d040967197e3a46f0b3c9889916f64a read_linear
hash vh1:44fabe742a265cbeacb7d38729b0bf9d89dd1406f1f767854fcc3abdc18cd6b0 promise_of
hash vh1:6af683db7452e011309365a1e10eb8d2a262957fb12b7594e50d81d472a2f09e is_checked
hash vh1:c28ec3238bed4e6139950956128eed0ba9931c5a02de191805c836fc4c0e6b8a checks_at_run_time
hash vh1:3230f802ec4c85d61bb7d92797709f6726a59e2a5ff2f8d2e2d2613fcc0e28a7 mention_root
hash vh1:ea905961b488673a448b8230f9c04c22a178cb69fcbe905e58f9221ee8933220 parameter_at
hash vh1:f9f28c1415929b2b1772641b99247602ec817b820cc95615371bb8824903b09a stated_contracts
