# voltaic 2 signature sidecar — generated, do not edit
mode_conflicts : &Program -> &[Inferred] -> Vec<ModeConflict> @ program shared, definitions shared
conflicts_in : &FnDecl -> Option<&str> -> &[Inferred] -> &crate::declarations::Declarations -> Vec<ModeConflict> @ f owned, owner shared, definitions shared, known shared
written_pin : &Param -> Option<Mode> ! none @ p shared
pin_span : &FnDecl -> &Param -> Span @ f shared, p shared
mutated_at : &FnDecl -> Option<&str> -> &str -> &[Inferred] -> &crate::declarations::Declarations -> Option<Span> ! none @ f shared, owner shared, binder shared, definitions shared, known shared
ModeConflict.name field
ModeConflict.binder field
ModeConflict.written field
ModeConflict.demanded field
ModeConflict.pinned field
ModeConflict.used field
