# voltaic interface 1.0 — generated, do not edit
edition 4.0
where_entry_is_a_function : &Parser -> bool @ p shared
where_group : &[Stmt] -> &[Pattern] -> Result<(), ParseError> ! fail ParseError @ entries shared, params shared
where_locals : &[Pattern] -> &mut Parser -> Result<Vec<Stmt>, ParseError> ! fail ParseError + panic + diverge @ params shared, p shared
where_body : &[Pattern] -> &mut Parser -> Result<Vec<Stmt>, ParseError> ! fail ParseError + panic + diverge @ params shared, p shared
ensures_clause : &mut Parser -> Result<Option<Refinement>, ParseError> ! fail ParseError @ p shared
opens_an_ensures : &Parser -> bool @ p shared
where_predicates : &mut Parser -> Result<Option<String>, ParseError> ! fail ParseError + mut last + diverge @ p shared
RESULT : &str
hash vh1:33bbb473b22c2079b2e6dc9a7b1253f4ceaee678c8d6bd33d4ef74dc4754a41b where_entry_is_a_function
hash vh1:6dd84188efb67f04f9ae28a2e6e5d21f02e90387c6905233fddd873f57f0c338 where_group
hash vh1:60917eaac166350f773623eb9df23d217c07137e0d60d92a84a44ed05c7c521e where_locals
hash vh1:082239d78135105dc761f56296bb80bcb52dc3c8b2b5c7b7bc3b04e5269d8582 where_body
hash vh1:0721a62987132d6d8e83e2a719a6439d9a3287c7d45bd385313142d35a41a435 ensures_clause
hash vh1:d0fe0cacfa161ac8d58ec5bc90ddc99efd22c00137b13a33b25c2d913cca5bbb RESULT
hash vh1:30003b10e5e8dee490b0c880291ecf0652e274d46fb41d01dce36e1c1190c39a where_predicates
