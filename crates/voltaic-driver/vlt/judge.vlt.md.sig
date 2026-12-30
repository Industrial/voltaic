# voltaic interface 1.0 — generated, do not edit
edition 4.0
judge : &Path -> &str -> &Program -> Vec<Diagnostic> ! mut best @ path shared, source owned, program shared
enclosing : &[Inferred] -> Span -> Option<&Inferred> ! none + mut best @ definitions shared, at shared
boundary : Option<&Inferred> -> Span -> Span @ __vlt_a0 shared, at owned
reported : Option<&Inferred> -> &Obligation -> Span -> Span @ owner owned, obligation shared, at owned
called_name : &str -> Span -> String @ source shared, at shared
stated : Option<&Inferred> -> &Obligation -> &voltaic_lattice::Mismatch -> &voltaic_lattice::Outcome -> &str -> Span -> String @ owner shared, obligation shared, mismatch shared, outcome shared, source shared, at shared
sides : &voltaic_lattice::Store -> usize -> &Obligation -> &voltaic_lattice::Outcome -> Span -> Vec<(Span, String)> @ store shared, at_index shared, obligation shared, outcome shared, at owned
opposing : &voltaic_lattice::Store -> usize -> Option<(Span, String)> ! none @ store shared, at_index shared
shares : &[voltaic_lattice::Variable] -> &voltaic_lattice::Constraint -> bool @ wanted shared, candidate shared
signature : &Inferred -> &voltaic_lattice::Outcome -> String @ definition shared, outcome shared
inferred_signature : Option<&Inferred> -> &voltaic_lattice::Outcome -> Vec<String> @ owner shared, outcome shared
advice : Option<&Inferred> -> &Obligation -> &voltaic_lattice::Provenance -> &voltaic_lattice::Outcome -> String @ owner shared, obligation shared, provenance shared, outcome shared
judgements : &Program -> Vec<(String, String)> @ program shared
hash vh1:eb3782a8ce5b167e4b55ec72cf737a63aa8bff318315e39ce88052814a15954e judge
hash vh1:b19f5ab8ee6d44efc26a5c134235db1fe10b0aa030f2a45636407b7c25941eb6 judgements
