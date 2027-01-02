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
sidecar_report : &Program -> &Path -> voltaic_lattice::Report ! mut d @ program shared, from shared
coloured_rows : &Program -> voltaic_lattice::Report -> voltaic_lattice::Report ! mut d @ program shared, report shared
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
hash vh1:1efe22443604f154c6212c0c206bdf713082493259ebbf70d5fddf01ec99b703 annotate
hash vh1:9daf712c8f033c882ba991726e7470f5c8227835413dd99e4ead540d76b8719a analyse
hash vh1:0d20888c1434f654b80150dfd1a9e98855e6cf5f86e5a89d92161f893131c682 analyse_at
hash vh1:cc83962caf6e48bfe7f48a0255348d5763fbbc6c59c7e48f90615a1f97910183 analyse_with
hash vh1:ad95b3e518789ac72f506ec6560f5884221b998cde0c7c8275b11ada6dd9f623 refinable
hash vh1:d50a6ca6b275d2efc93128e71c854d818ecd127e66fbc2b7d56ba08c225fa640 propagated_walk
hash vh1:04db1db2ea255b1735650ecb0d2800d3be94c5b77b47513ded8471cbef2fe37b rewalked
hash vh1:63191c359e16d724267745bab52e9926f714809a013573d30e8ebae45b6ee30d sidecar_report
hash vh1:9354a0a5fd065167d81d382c10323f2106d3daf1c3cc3d6fdac918e1d01acdaa coloured_rows
hash vh1:b736a2b8204eccee70f029dde920590c6eff36502e04e0c568cb12737adbff33 settle_members
hash vh1:2b2791316971d1ca777e96e566facb82d6459d22cd9cacf2446731c471b494ce settle_members_at
hash vh1:c48f217f72a891c1b2656d18514e57dd4e2ae8a6d368fa800b7379db4c85f3e5 refusals
hash vh1:5d216691be04d784b78b41ebdbd02c1b5599c16ad32eeacc8891f105a28ed1d5 retired_headers
hash vh1:3bcad9472be6e4ac71107aef62191b339a0f5aea684e36e71cd84246adcb29b5 RETIRED_HEADER
