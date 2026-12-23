# voltaic 2 signature sidecar — generated, do not edit
one_scrutinee : &[Option<Vec<TokenKind>>] -> &[(Option<Condition>, Block, usize, Vec<Trivia>)] -> bool @ heads shared, rows shared
same_kinds : &[TokenKind] -> &[TokenKind] -> bool @ a shared, b shared
same_kind : &TokenKind -> &TokenKind -> bool @ a shared, b shared
match_rows : Vec<(Option<Condition>, Block, usize, Vec<Trivia>)> -> usize -> Expr ! mut scrutinee + panic @ rows shared, end owned
