# voltaic interface 1.0 — generated, do not edit
edition 4.0
refusals : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store shared, outcome shared
solved : &Store -> &Outcome -> Span -> Option<String> ! none @ store shared, outcome shared, at shared
MARK : &str
hash vh1:3688fff22313acfdb43f56d7786f3aa3dfbddc4885eaf6669a023326ff3eaf1a MARK
hash vh1:f8d46b626b920d6af08a10c032d0e13e36409c15f41913f9408bb80130aeabaf refusals
