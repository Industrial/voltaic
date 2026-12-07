# voltaic 2 signature sidecar — generated, do not edit
annotate : &mut Program -> Vec<Unresolved> @ program shared
analyse : &mut Program -> Analysis @ program owned
analyse_at : &mut Program -> &Path -> Analysis @ program owned, from owned
analyse_with : &mut Program -> &Path -> bool -> Analysis @ program shared, from shared, refining shared
pinned_below : &Program -> &[voltaic_lattice::Inferred] -> Vec<Unresolved> @ program shared, definitions shared
settle_members : &mut Program -> () @ program shared
settle_members_at : &mut Program -> &Path -> () @ program shared, from shared
settle : &mut Program -> &Path -> Vec<Unresolved> @ program shared, from shared
settle_items : &mut [Item] -> &mut Vec<Requirement> -> () @ items shared, known shared
latest_head : &[Requirement] -> &str -> &str -> Option<&voltaic_ast::SignatureHead> ! none @ known shared, class_name shared, member shared
method_spans : &Store -> &Outcome -> &Declarations -> Vec<Span> @ store shared, outcome shared, known shared
methods_of : &mut Item -> Vec<&mut FnDecl> @ item shared
written_for : &str -> voltaic_ast::Span -> &[Filled] -> Option<Ty> ! none @ name shared, span shared, filled shared
modes_for : &str -> voltaic_ast::Span -> &[Filled] -> Vec<(String, Mode)> @ name shared, span shared, filled shared
receiver_mode : &[(String, Mode)] -> Mode @ modes shared
fill : &mut FnDecl -> &Ty -> &[(String, Mode)] -> bool ! mut f + mut reaching + mut written @ f unique, whole shared, modes shared
name_lifetimes : &mut FnDecl -> &[(String, Mode)] -> () ! mut reaching + mut written @ f shared, modes shared
escapes : &str -> &[(String, Mode)] -> bool @ binder shared, modes shared
lifetime_named : &str -> String @ text shared
spine_of : &Ty -> usize -> Option<(Vec<String>, String)> ! none @ whole shared, arity shared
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
