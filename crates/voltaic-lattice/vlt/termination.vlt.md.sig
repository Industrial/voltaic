# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_recursion : Witness -> bool @ it shared
explained : Witness -> &str -> String @ it shared, shown shared
witnesses : &Program -> Vec<Witness> ! mut at + mut best + mut changed + mut count + diverge @ program shared
recurses : &[Witness] -> &str -> bool @ found shared, name shared
unbounded : &Expr -> bool @ source shared
functions_of : &Program -> Vec<(&FnDecl, bool)> @ program shared
walked : &FnDecl -> bool -> Walk ! diverge @ f shared, member owned
explicit_receiver : &Pattern -> bool @ __vlt_a0 shared
structural : &Walk -> &mut Vec<Witness> -> () ! mut at + mut best + mut count + diverge @ walk shared, found shared
edges_of : &[Walk] -> Vec<(String, Vec<String>)> @ walks shared
reaching : &[(String, Vec<String>)] -> &str -> Vec<String> ! mut changed + diverge @ edges shared, target shared
visit_block : &Block -> &mut Walk -> () ! diverge @ block shared, walk shared
visit_condition : &Condition -> &mut Walk -> () ! diverge @ condition shared, walk shared
visit_all : &[Expr] -> &mut Walk -> () ! diverge @ items shared, walk shared
visit : &Expr -> &mut Walk -> () ! diverge @ e shared, walk shared
recursive_call : &mut Walk -> Span -> usize -> Vec<&Expr> -> () @ walk shared, span owned, offset shared, actual shared
origin : &Expr -> &Walk -> Option<(usize, bool)> ! none @ e shared, walk owned
size_of : &Walk -> &str -> Option<(usize, bool)> ! none @ walk shared, name shared
bind_pattern : &Pattern -> Option<(usize, bool)> -> &mut Walk -> () ! diverge @ pattern shared, from shared, walk shared
bound : &mut Walk -> &str -> Option<(usize, bool)> -> () @ walk shared, name shared, from shared
bind : &mut Walk -> &str -> usize -> bool -> () @ walk shared, name shared, at owned, strict owned
forget : &mut Walk -> &str -> () @ walk shared, name shared
foreign : &Walk -> &str -> bool @ walk shared, text shared
last_segment : &str -> &str @ path owned
VIEWS : &[&str]
ENDLESS_SOURCES : &[&str]
Cause.0 field
Witness.function field
Witness.span field
Witness.cause field
Witness.is_recursion method
Witness.explained method
Walk.name field
Walk.member field
Walk.owner field
Walk.offset field
Walk.sizes field
Walk.locals field
Walk.recursive field
Walk.calls field
Walk.loops field
Cause.Unstructured variant 0
Cause.Unshrunk variant 1
Cause.Mutual variant 1
Cause.Endless variant 0
hash vh1:6af868085fdc5410e61c3ac31b2c8f94b1b9d1d0ac8d71a236ad712999368b93 VIEWS
hash vh1:28710a40698a368e01d27caddc284671109c84c014f63c45a656dfe8e8762bbe ENDLESS_SOURCES
hash vh1:1f51cd510f266b7161a8aefa30521d4228af55cbe1917364d872b8010814940d Cause
hash vh1:ccdf919e395df8e413eb7aca85107ab6b28be7816435f2ec2309fba9ed633a5f Witness
hash vh1:78974a1efc373cb54499f1257e2499a621837ef12cfb31caa4cffb85108cc506 Witness::is_recursion
hash vh1:a24f71c4916b803e1fbd4f5c7bbd8834e95f592b71542b33745f9178fbc50222 Witness::explained
hash vh1:ad04b94575832d43eddd335e12adf861b0a9bebe97d7c1c54ac9e0950714aae8 witnesses
hash vh1:0abbad8c283a7033f022fea80d75c3457ef47a38fc68f54e89aa15542d3528e1 recurses
hash vh1:c58f4fa760071d127bf9ceebd73e3911c9d4e2c254a5f106bf56607a26c73afe unbounded
