# voltaic 2 signature sidecar — generated, do not edit
is_binder : Local -> bool @ it shared
covers : Local -> usize -> bool @ it shared, offset shared
reaches : Local -> usize -> bool @ it shared, offset shared
type_at : Query -> usize -> Option<Typing> ! none @ it shared, offset shared
type_of : Query -> Span -> Option<Ty> ! none @ it shared, span shared
scope_at : Query -> usize -> Vec<Named> ! none @ it shared, offset shared
definition_of : Query -> &str -> Option<Span> ! none @ it shared, name shared
binder_at : Query -> usize -> Option<Local> ! none @ it shared, offset shared
uses_of : Query -> &Local -> Vec<Span> ! none @ it shared, binder shared
lets : Query -> Vec<(Span, Ty)> @ it shared
local_at : Query -> usize -> Option<&Local> ! none @ it shared, offset shared
binder_of : Query -> &str -> usize -> Option<&Local> ! none @ it shared, name shared, offset shared
defined_by : Query -> &Local -> Option<&Inferred> ! none @ it shared, local shared
mode_of : Query -> &Local -> Option<Mode> ! none @ it shared, local shared
of : &Program -> Query @ program shared
importing : &Program -> &crate::declarations::Declarations -> Query @ program shared, imported shared
Local.name field
Local.span field
Local.ty field
Local.site field
Local.written field
Local.visible field
Local.is_binder method
Local.covers method
Local.reaches method
Typing.name field
Typing.span field
Typing.ty field
Typing.row field
Typing.mode field
Named.name field
Named.scheme field
Named.span field
Named.site field
Query.report field
Query.outcome field
Query.type_at method
Query.type_of method
Query.scope_at method
Query.definition_of method
Query.binder_at method
Query.uses_of method
Query.lets method
Query.local_at method
Query.binder_of method
Query.defined_by method
Query.mode_of method
Query.of method
Query.importing method
