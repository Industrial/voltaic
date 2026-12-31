# voltaic interface 1.0 — generated, do not edit
edition 4.0
annotate : &mut Program -> Vec<Unresolved> ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared
analyse : &mut Program -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared
analyse_at : &mut Program -> &Path -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program owned, from owned
analyse_with : &mut Program -> &Path -> bool -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared, from shared, refining shared
analyse_in : &mut Program -> &Path -> bool -> Analysis ! mut cursor + mut f + mut found + mut outcome + mut pair + mut positions + mut published + mut reaching + mut shown + mut taken + mut written + diverge @ program shared, from shared, refining shared
refinable : &mut Program -> &Path -> () ! diverge @ program shared, from shared
propagated_walk : &mut Program -> &Path -> &voltaic_lattice::Declarations -> &voltaic_lattice::Declarations -> (voltaic_lattice::Report, Outcome) @ program owned, from owned, known shared, published owned
rewalked : &Program -> &Path -> &voltaic_lattice::Declarations -> (voltaic_lattice::Report, Outcome) @ program shared, from owned, published owned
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
hash vh1:272a0753381b1cead058621097eb63a29ce646d6e34e33488fceea9c9be8e270 annotate
hash vh1:6d9ab456abe040c3d737b87891bba0f8ea47a9f82894b9b12370097c1f2f80f4 analyse
hash vh1:2c3b0cdfd56fcde50048d7623efa6e6c91131f138514227ec64b8c841882ae71 analyse_at
hash vh1:bb8a0a0a2f9bb0c5f68933bca7fd98fd2692a71bfea8739bf54b5854c2930ae7 analyse_with
hash vh1:0d057bdf3f2a3b7660cefb056848b019ccd5302e50fa8a3b5bfddca02c0b6cbb refinable
hash vh1:09e24f357d548c56c5f407dda020dc5536a02ec1d17f6fa1e02aa9d8f0265c13 propagated_walk
hash vh1:04db1db2ea255b1735650ecb0d2800d3be94c5b77b47513ded8471cbef2fe37b rewalked
hash vh1:2b9d6a3de29f5cc801f9f76827e5310c9a11e10c3d90775af587fcda32975a97 sidecar_report
hash vh1:6ec4a13d1e2b587249eb5741b103332f8f871ec1d4776fa165b27532404d41f7 settle_members
hash vh1:e7a443824f03247d6f8e22355c8a1688fec069f3861c688e4e411dd9bcff1a8e settle_members_at
hash vh1:80f3cc379de8fff0f810491342880da5c33d7f82cda5f8df03147be522de9e07 refusals
hash vh1:fe84af87dcdaecf13d18c2e018c44f0635e2f97eeb58eb6304b8054de7e6d1bf retired_headers
hash vh1:9639e407e43bce1f4cb8ae851772b60e147e39fd5b80e4b8d0cef8dbd9396bed RETIRED_HEADER
