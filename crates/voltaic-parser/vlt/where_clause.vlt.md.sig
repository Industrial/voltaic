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
hash vh1:836c930f77d02ef9f29900f7f075155d50403a35fe8d641905b75d2b8695bb16 where_entry_is_a_function
hash vh1:6858fd69685a54f6ec03242a11f5b24af025dc17dc2929fec173b6810eace740 where_group
hash vh1:b316f7e3461807fa9560c2acf77231582a47bfb62885ebaff874c1569b51fee7 where_locals
hash vh1:bbca78a6b4e2af67a663606d37d34dfc1bf403766c4b949a2e102517db27bc31 where_body
hash vh1:1d586517594211c599e77a062c44742b7cef0c2c5420504666b8d6388e254345 ensures_clause
hash vh1:d0fe0cacfa161ac8d58ec5bc90ddc99efd22c00137b13a33b25c2d913cca5bbb RESULT
hash vh1:d149ef9d1f1030bd235a4cd64dc525a8af0a86a6cae015557b4c5d6fb6740f61 where_predicates
