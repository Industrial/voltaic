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
hash vh1:5632c7c0c2e4616f9e87c2919b31c1a5e31a7bf66f7244c678ab6598ad1dd3b0 where_locals
hash vh1:3b81037e95dbaa14c186fce99065e8bf64a3106a9500325261475019e6d9ea1f where_body
hash vh1:633dcf20c2bbe308c516366c9333471043d274f3cde0e46df1cac9800312195b ensures_clause
hash vh1:d0fe0cacfa161ac8d58ec5bc90ddc99efd22c00137b13a33b25c2d913cca5bbb RESULT
hash vh1:0c895887de8cb47ae25b7899de4984676259654765f1169e90b553b5d8eb1f3e where_predicates
