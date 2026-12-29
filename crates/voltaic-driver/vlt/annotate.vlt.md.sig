# voltaic interface 1.0 — generated, do not edit
edition 4.0
annotate : &mut Program -> Vec<Unresolved> ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared
analyse : &mut Program -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared
analyse_at : &mut Program -> &Path -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program owned, from owned
analyse_with : &mut Program -> &Path -> bool -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared, from shared, refining shared
propagated_walk : &mut Program -> &Path -> &voltaic_lattice::Declarations -> &voltaic_lattice::Declarations -> (voltaic_lattice::Report, Outcome) @ program owned, from owned, known shared, published owned
rewalked : &Program -> &Path -> &voltaic_lattice::Declarations -> (voltaic_lattice::Report, Outcome) @ program shared, from shared, published shared
sidecar_report : &Program -> &Path -> voltaic_lattice::Report @ program shared, from shared
pinned_below : &Program -> &[voltaic_lattice::Inferred] -> Vec<Unresolved> @ program shared, definitions shared
settle_members : &mut Program -> () ! diverge @ program shared
settle_members_at : &mut Program -> &Path -> () ! diverge @ program shared, from shared
settle : &mut Program -> &Path -> Vec<Unresolved> ! diverge @ program shared, from shared
settle_items : &mut [Item] -> &mut Vec<Requirement> -> &mut Vec<(String, String)> -> () ! diverge @ items shared, known shared, kinded shared
latest_head : &[Requirement] -> &str -> &str -> Option<&voltaic_ast::SignatureHead> ! none @ known shared, class_name shared, member shared
method_spans : &Store -> &Outcome -> &Declarations -> Vec<Span> @ store shared, outcome shared, known shared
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
hash vh1:00292a6381170020a85643668f1b1d32d6a9d5ee5957cd94c8c26b6a3d6ae5dc annotate
hash vh1:a8f5f34bbb6bcad5c749bfaaa846ad3b10dadeb0acc8a51f3aca20f422e3e15e analyse
hash vh1:d761d72ab62fd3ccb515913bee967349846d9dd734189a7552126dd40ec8df49 analyse_at
hash vh1:42f37381153804af98281a407864cdbd4b950fada39950bb4fdba3097098e951 analyse_with
hash vh1:9324f34177ab263d2636011403070fe69a64ca5c226b98d25d75af15f6f722e8 propagated_walk
hash vh1:77f09f9682f4620a8aefac427340ae607520a41bf6b91bbaa622798c6053a572 rewalked
hash vh1:0ccb0df562732498d3c6c1fb428e0e36d5c9f980747e1e1a522c4552209559c8 sidecar_report
hash vh1:a0ac5ec20542991554d6a26a8657dcdc989cfce0faa3afd2bd25ee1aa6043cdd settle_members
hash vh1:e0dfd2947f5d9f6760c5c757250c97c8360648818c25e555eb0df1fa2e7a5f76 settle_members_at
hash vh1:3bf42e013fb74ec0eb6bf35c9f241b034f432bf88f726d7e0cb5ff1aca957ff7 refusals
hash vh1:fe84af87dcdaecf13d18c2e018c44f0635e2f97eeb58eb6304b8054de7e6d1bf retired_headers
hash vh1:9639e407e43bce1f4cb8ae851772b60e147e39fd5b80e4b8d0cef8dbd9396bed RETIRED_HEADER
