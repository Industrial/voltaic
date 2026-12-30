# voltaic interface 1.0 — generated, do not edit
edition 4.0
annotate : &mut Program -> Vec<Unresolved> ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared
analyse : &mut Program -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared
analyse_at : &mut Program -> &Path -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program owned, from owned
analyse_with : &mut Program -> &Path -> bool -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared, from shared, refining shared
analyse_in : &mut Program -> &Path -> bool -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared, from shared, refining shared
propagated_walk : &mut Program -> &Path -> &voltaic_lattice::Declarations -> &voltaic_lattice::Declarations -> (voltaic_lattice::Report, Outcome) @ program owned, from owned, known shared, published owned
rewalked : &Program -> &Path -> &voltaic_lattice::Declarations -> (voltaic_lattice::Report, Outcome) @ program shared, from shared, published shared
sidecar_report : &Program -> &Path -> voltaic_lattice::Report @ program shared, from shared
pinned_below : &Program -> &[voltaic_lattice::Inferred] -> Vec<Unresolved> @ program shared, definitions shared
settle_members : &mut Program -> () ! diverge @ program shared
settle_members_at : &mut Program -> &Path -> () ! diverge @ program shared, from shared
settle : &mut Program -> &Path -> Vec<Unresolved> ! diverge @ program shared, from shared
settle_items : &mut [Item] -> &mut Vec<Requirement> -> &mut Vec<(String, String)> -> () ! diverge @ items shared, known shared, kinded shared
latest_head : &[Requirement] -> &str -> &str -> Option<&voltaic_ast::SignatureHead> ! none @ known shared, class_name shared, member shared
method_spans : &Store -> &Outcome -> &Declarations -> &[voltaic_lattice::Inferred] -> Vec<Span> @ store shared, outcome shared, known shared, definitions shared
own_access : &[voltaic_lattice::Inferred] -> &str -> &str -> Span -> bool @ definitions shared, owner shared, name shared, at shared
methods_of : &mut Item -> Vec<&mut FnDecl> ! diverge @ item shared
written_for : &str -> voltaic_ast::Span -> &[Filled] -> Option<Ty> ! none @ name shared, span shared, filled shared
modes_for : &str -> voltaic_ast::Span -> &[Filled] -> Vec<(String, Mode)> @ name shared, span shared, filled shared
receiver_mode : &[(String, Mode)] -> Mode @ modes shared
fill : &mut FnDecl -> &Ty -> &[(String, Mode)] -> &[voltaic_ast::Span] -> &[String] -> &mut Vec<(String, Vec<bool>)> -> bool ! mut cursor + mut f + mut pair + mut positions + mut reaching + mut shown + mut taken + mut written + diverge @ f unique, whole shared, modes shared, borrowing shared, owned_types shared, sites shared
name_lifetimes : &mut FnDecl -> &[(String, Mode)] -> () ! mut positions + mut reaching + mut written @ f shared, modes shared
escapes : &str -> &[(String, Mode)] -> bool @ binder shared, modes shared
lifetime_named : &str -> String @ text shared
spine_of : &Ty -> usize -> Option<(Vec<String>, String)> ! none + mut cursor + mut taken + diverge @ whole shared, arity shared
arrow_parts : &Ty -> Option<(Ty, Ty)> ! none @ held shared
refusals : &Path -> &str -> &[Unresolved] -> Vec<Diagnostic> @ path shared, source shared, open shared
refusal_message : &Unresolved -> String @ one shared
refusal_help : &Unresolved -> String @ one shared
retired_headers : &Program -> &[Requirement] -> Vec<Unresolved> @ program shared, known shared
RETIRED_HEADER : &str
Filled.name field
Filled.ty field
Filled.span field
Filled.modes field
Unresolved.name field
Unresolved.shown field
Unresolved.span field
Unresolved.code field
Unresolved.related field
Analysis.open field
Analysis.methods field
Analysis.instances field
hash vh1:67740bfedc527ae89ef209bf43300e1c137471c6375520658b0ca17374ec78b2 Unresolved
hash vh1:05e52d854307e515a57f3c26df249c9db0b68bea146b2b20e13b276581fe1dc3 Analysis
hash vh1:8ed2d83db89a14bf06c96a50b22aa17ebb11b132e52687ffbb89509dc47a7f50 annotate
hash vh1:2d9f4b355a636d8a7424ab0ee02af839a858b2f518185d985a8c6f6c2a90a90c analyse
hash vh1:a0aea41c954630a7fd336f637ec26cc9e4dd4e33a2e0aaac937301a870f048ce analyse_at
hash vh1:89764c37e13d524fc9b46001eac2af34689b266e490a1ef4ddac0be2a48fae48 analyse_with
hash vh1:056aa2d8ea5952bd077cd58d709e486ff10d539f13ad8f990e4fee84417610d7 propagated_walk
hash vh1:a1d1963f10ed73413a916947eeeb7a86a5cf1dfd51032c8f5e1ae9c7c6409f55 rewalked
hash vh1:bdb929b230b61d6dd29c197a93977e19040a8fb5aa9fdb922d8e5d110d165fed sidecar_report
hash vh1:afb8307edad9018396be348078eea42be53f7c242377f5d0c61a704795256bfc settle_members
hash vh1:f923a1a6adf8e2da85f324d43e33b1464d353e39b09b95b78203702843ed08f2 settle_members_at
hash vh1:633e34aee92dd1b3fe523b875613bed1346523cc5e0ed9e75440f207b26dc3e5 refusals
hash vh1:fe84af87dcdaecf13d18c2e018c44f0635e2f97eeb58eb6304b8054de7e6d1bf retired_headers
hash vh1:9639e407e43bce1f4cb8ae851772b60e147e39fd5b80e4b8d0cef8dbd9396bed RETIRED_HEADER
