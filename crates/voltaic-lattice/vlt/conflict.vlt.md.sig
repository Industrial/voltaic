# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:94918b2530715a3f20077fc09ac9dcdfc28489040c8373102e4fd882899ea58f ModeConflict
hash vh1:49f5648101d77a111341b2499ed1b582a5eafe27e147f3c133cde6c9d27c1296 mode_conflicts
