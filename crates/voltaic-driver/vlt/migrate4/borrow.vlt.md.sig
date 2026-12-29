# voltaic interface 1.0 — generated, do not edit
edition 4.0
borrow_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut floor + mut hole + mut removed + diverge @ path shared, text owned
without_std : &Path -> &str -> Option<(Vec<(voltaic_ast::Span, voltaic_ast::Span)>, voltaic_lattice::Query)> ! none @ path shared, text shared
shared_with : Vec<(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>)> -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>)> @ calls shared, plain shared
unborrowed_without_std : &Path -> &str -> &str -> &voltaic_lattice::Query -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> ! mut floor + mut hole + mut removed @ path owned, text owned, bare owned, before owned, found owned
consistent : &str -> &[(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> @ text shared, calls shared
genuine : &str -> &(voltaic_ast::Span, voltaic_ast::Span) -> bool @ text shared, site shared
in_code : &str -> usize -> bool @ text shared, at shared
relative : &(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>) -> Vec<(usize, usize, usize, usize)> @ call shared
unborrowed : &Path -> &str -> &str -> &voltaic_lattice::Query -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> ! mut floor + mut hole + mut removed @ path shared, text shared, bare shared, before shared, found shared
judged_differently : &voltaic_lattice::Query -> &voltaic_lattice::Query -> Vec<voltaic_ast::Span> ! mut hole @ before shared, after shared
unnumbered : &str -> String ! mut hole @ shown shared
chosen : &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> ! mut floor @ found shared
bare_arguments : &str -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> String ! mut floor @ text shared, found shared
placed : &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<((voltaic_ast::Span, voltaic_ast::Span), voltaic_ast::Span)> ! mut floor + mut removed @ found shared
BORROW : Rewrite
hash vh1:bb7885bdbb266bcbf121df598bfa27166926a80a9e98df837a29d7c516a3ee5d BORROW
