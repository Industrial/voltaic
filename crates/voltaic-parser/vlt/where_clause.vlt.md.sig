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
hash vh1:f836c3df5f3c3bac1b33986d50d038d20b7eda11d8d08b573dc1abbbfcaa2a8e where_locals
hash vh1:130bcc460766fa8d483b015d699ec08b52a82959efb91afebc6fc4d5c0c6bd3e where_body
hash vh1:1ad557fea75e76c344d7e3d0ed6a4b26bf3d6a6ceaf070a863ecb84c0239d5da ensures_clause
hash vh1:d0fe0cacfa161ac8d58ec5bc90ddc99efd22c00137b13a33b25c2d913cca5bbb RESULT
hash vh1:0c895887de8cb47ae25b7899de4984676259654765f1169e90b553b5d8eb1f3e where_predicates
