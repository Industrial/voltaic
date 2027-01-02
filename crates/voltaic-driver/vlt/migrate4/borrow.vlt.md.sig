# voltaic interface 1.0 — generated, do not edit
edition 4.0
borrow_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut floor + mut hole + mut removed + diverge @ path shared, text owned
without_std : &Path -> &str -> Option<WithoutStd> ! none @ path shared, text shared
shared_with : Vec<(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>)> -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>)> @ calls shared, plain shared
unborrowed_without_std : &Path -> &str -> &str -> &voltaic_lattice::Query -> &[(voltaic_ast::Span, bool)] -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> ! mut floor + mut hole + mut removed @ path owned, text owned, bare owned, before owned, was owned, found owned
consistent : &str -> &[(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> @ text shared, calls shared
genuine : &str -> &(voltaic_ast::Span, voltaic_ast::Span) -> bool @ text shared, site shared
in_code : &str -> usize -> bool @ text shared, at shared
relative : &(voltaic_ast::Span, Vec<(voltaic_ast::Span, voltaic_ast::Span)>) -> Vec<(usize, usize, usize, usize)> @ call shared
unborrowed : &Path -> &str -> &str -> &voltaic_lattice::Query -> &[(voltaic_ast::Span, bool)] -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> ! mut floor + mut hole + mut removed @ path shared, text shared, bare shared, before shared, was shared, found shared
unlent : &[(voltaic_ast::Span, bool)] -> &[(voltaic_ast::Span, bool)] -> &voltaic_lattice::Query -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<voltaic_ast::Span> ! mut floor @ was shared, now shared, before shared, found shared
removed_before : &[(voltaic_ast::Span, voltaic_ast::Span)] -> usize -> usize ! mut floor @ found shared, at shared
enclosing : &voltaic_lattice::Query -> voltaic_ast::Span -> voltaic_ast::Span @ query shared, span shared
judged_differently : &voltaic_lattice::Query -> &voltaic_lattice::Query -> Vec<voltaic_ast::Span> ! mut hole @ before shared, after shared
unnumbered : &str -> String ! mut hole @ shown shared
chosen : &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<(voltaic_ast::Span, voltaic_ast::Span)> ! mut floor @ found shared
bare_arguments : &str -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> String ! mut floor @ text shared, found shared
placed : &[(voltaic_ast::Span, voltaic_ast::Span)] -> Vec<((voltaic_ast::Span, voltaic_ast::Span), voltaic_ast::Span)> ! mut floor + mut removed @ found shared
BORROW : Rewrite
WithoutStd.sites field
WithoutStd.query field
WithoutStd.lent field
hash vh1:fc6a7b589a72c422cd6a408e973dcd46ca47ab0f6d1f6f7434f8d9512d8db49b BORROW
