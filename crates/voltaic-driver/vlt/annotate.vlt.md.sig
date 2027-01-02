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
hash vh1:15cb7617e02b554640f3afdc1f6e4b02cd851a61e97742eb460d1f97e683a0b5 annotate
hash vh1:3b96ef95aa1b3c619f702e90f8c39015ebbf0e9a87856043919ce4f69b27ca17 analyse
hash vh1:9fbedd4e17bcaecf233fb67d81070b073a5ce44d7f912b94c807c7ce38a16b95 analyse_at
hash vh1:0b29c96af2bd6410e5918bdefd8e59b8aec4a9777bedd67ca0ebaaec1cab6603 analyse_with
hash vh1:f82611227ad735260a3f3115095bd56ccb2e19e5522d35a35a12756f3ae308c6 refinable
hash vh1:d50a6ca6b275d2efc93128e71c854d818ecd127e66fbc2b7d56ba08c225fa640 propagated_walk
hash vh1:04db1db2ea255b1735650ecb0d2800d3be94c5b77b47513ded8471cbef2fe37b rewalked
hash vh1:63191c359e16d724267745bab52e9926f714809a013573d30e8ebae45b6ee30d sidecar_report
hash vh1:9354a0a5fd065167d81d382c10323f2106d3daf1c3cc3d6fdac918e1d01acdaa coloured_rows
hash vh1:b8bcf93785a1d51885baeb5cbc30741bb1fd2bdeb50208e607d494a3e331ffb9 settle_members
hash vh1:9a1cb13f0361a6493ba21d56f3bf9101874693a07b6d7edcf619b094303eb323 settle_members_at
hash vh1:99b03482df977c740af9b6b0d4d78b1013e56cc2caf82c1dda493438d3e1def2 refusals
