# voltaic interface 1.0 — generated, do not edit
edition 4.0
refusals : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store shared, outcome shared
solved : &Store -> &Outcome -> Span -> Option<String> ! none @ store shared, outcome shared, at shared
MARK : &str
hash vh1:3688fff22313acfdb43f56d7786f3aa3dfbddc4885eaf6669a023326ff3eaf1a MARK
hash vh1:4d06fe8b48cdaf73e75d41a4235bd27badc2ff30abf7aaf4cba24c8b6e86b1d9 refusals
