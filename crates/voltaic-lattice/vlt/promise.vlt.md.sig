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
hash vh1:90e63027f5a88e4b5207d9607c0b94e1ccfab13127b0ca2391aae4329d0313d6 Ensured::at_call
hash vh1:4da2fb094cadde68361709b46e29a0464c7e4eac59e0c12a43c6092545d488a0 ensured_of
hash vh1:a6540c1ed7cd09342d7170b8f014d46d828d28f6e88e6650f45b9a2f433024a8 ensured_in
hash vh1:753404b57b694f78868d20e029f582eb2214e78266431cd0f966163523bb8da1 ensured_published
hash vh1:c39e31e9ef592e480af071426f912e83424cafe2d45b3e9b2450c5a7254cc700 read_linear
hash vh1:921c28b765f1078919caaacb3de6692e9e9eadbd59f8f3fd979750801b8279bc promise_of
hash vh1:6af683db7452e011309365a1e10eb8d2a262957fb12b7594e50d81d472a2f09e is_checked
hash vh1:c28ec3238bed4e6139950956128eed0ba9931c5a02de191805c836fc4c0e6b8a checks_at_run_time
hash vh1:3230f802ec4c85d61bb7d92797709f6726a59e2a5ff2f8d2e2d2613fcc0e28a7 mention_root
hash vh1:6e5f12b9703aaf740c885b5d41c4ba1d504cbede917bbd3a4e9919a586913b87 parameter_at
hash vh1:780bdfd15dc155cb0b9b469f0d0c139d183d77454d948e5ca69cfb91faa26b79 stated_contracts
