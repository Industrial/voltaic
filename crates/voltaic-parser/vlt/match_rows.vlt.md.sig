# voltaic interface 1.0 — generated, do not edit
edition 4.0
one_scrutinee : &[Option<Vec<TokenKind>>] -> &[(Option<Condition>, Block, usize, Vec<Trivia>)] -> bool @ heads shared, rows shared
same_kinds : &[TokenKind] -> &[TokenKind] -> bool @ a shared, b shared
same_kind : &TokenKind -> &TokenKind -> bool @ a shared, b shared
match_rows : Vec<(Option<Condition>, Block, usize, Vec<Trivia>)> -> usize -> Expr ! mut scrutinee + panic @ rows shared, end owned
hash vh1:483c7c7f7693e4e0ae4b52ed162b7b1e00a050cab16a124555e2a3c7f9379a98 one_scrutinee
hash vh1:93002baac0d94628a4650d078182a5122cb5743c2fd2de85ddc6f43740681063 match_rows
