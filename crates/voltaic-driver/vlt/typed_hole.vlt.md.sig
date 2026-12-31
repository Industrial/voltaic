# voltaic interface 1.0 — generated, do not edit
edition 4.0
refusals : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store shared, outcome shared
solved : &Store -> &Outcome -> Span -> Option<String> ! none @ store shared, outcome shared, at shared
MARK : &str
hash vh1:3688fff22313acfdb43f56d7786f3aa3dfbddc4885eaf6669a023326ff3eaf1a MARK
hash vh1:b363dd796279db9cfcc5a2174bd74ede6feba5d7db1cd85d10d06305b3601d0a refusals
