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
hash vh1:d39e83e992e2d353b4884887352921aab2ab1c1c7619906e8236ed0ca911e970 where_locals
hash vh1:6bae67b66cad8f132eeb84a20d236b1bceea013a7962c30b5bc5eaf40c086e92 where_body
hash vh1:cd0b7620015f7e80c36142b20d0684c7479864c2f3f20d099011aa4f235a7f24 ensures_clause
hash vh1:d0fe0cacfa161ac8d58ec5bc90ddc99efd22c00137b13a33b25c2d913cca5bbb RESULT
hash vh1:d149ef9d1f1030bd235a4cd64dc525a8af0a86a6cae015557b4c5d6fb6740f61 where_predicates
