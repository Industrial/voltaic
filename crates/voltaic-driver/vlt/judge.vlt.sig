# voltaic 2 signature sidecar — generated, do not edit
judge : &Path -> &str -> &Program -> Vec<Diagnostic> ! mut best @ path shared, source shared, program shared
enclosing : &[Inferred] -> Span -> Option<&Inferred> ! none + mut best @ definitions shared, at shared
boundary : Option<&Inferred> -> Span -> Span @ owner shared, at owned
stated : Option<&Inferred> -> &Obligation -> &voltaic_lattice::Mismatch -> &voltaic_lattice::Outcome -> String @ owner shared, obligation shared, mismatch shared, outcome shared
sides : &voltaic_lattice::Store -> usize -> &Obligation -> &voltaic_lattice::Outcome -> Span -> Vec<(Span, String)> @ store shared, at_index shared, obligation shared, outcome shared, at owned
opposing : &voltaic_lattice::Store -> usize -> Option<(Span, String)> ! none @ store shared, at_index shared
shares : &[voltaic_lattice::Variable] -> &voltaic_lattice::Constraint -> bool @ wanted shared, candidate shared
signature : &Inferred -> &voltaic_lattice::Outcome -> String @ definition shared, outcome shared
inferred_signature : Option<&Inferred> -> &voltaic_lattice::Outcome -> Vec<String> @ owner shared, outcome shared
advice : Option<&Inferred> -> &Obligation -> &voltaic_lattice::Provenance -> &voltaic_lattice::Outcome -> String @ owner shared, obligation shared, provenance shared, outcome shared
judgements : &Program -> Vec<(String, String)> @ program shared
