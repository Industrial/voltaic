# voltaic 2 signature sidecar — generated, do not edit
refusals : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store shared, outcome shared
solved : &Store -> &Outcome -> Span -> Option<String> ! none @ store shared, outcome shared, at shared
MARK : &str
