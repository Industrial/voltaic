# voltaic 2 signature sidecar — generated, do not edit
mode_conflicts : &Program -> &[Inferred] -> Vec<ModeConflict> @ program shared, definitions shared
conflicts_in : &FnDecl -> &[Inferred] -> Vec<ModeConflict> @ f owned, definitions shared
written_pin : &Param -> Option<Mode> ! none @ p shared
pin_span : &FnDecl -> &Param -> Span @ f shared, p shared
mutated_at : &FnDecl -> &str -> &[Inferred] -> Option<Span> ! none @ f shared, binder shared, definitions shared
receiver_of : &[Inferred] -> &str -> Option<Mode> ! none @ definitions shared, name shared
ModeConflict.name field
ModeConflict.binder field
ModeConflict.written field
ModeConflict.demanded field
ModeConflict.pinned field
ModeConflict.used field
