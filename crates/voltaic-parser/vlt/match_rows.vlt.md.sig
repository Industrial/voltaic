# voltaic interface 1.0 — generated, do not edit
edition 4.0
one_scrutinee : &[Option<Vec<TokenKind>>] -> &[(Option<Condition>, Block, usize, Vec<Trivia>)] -> bool @ heads shared, rows shared
same_kinds : &[TokenKind] -> &[TokenKind] -> bool @ a shared, b shared
same_kind : &TokenKind -> &TokenKind -> bool @ a shared, b shared
match_rows : Vec<(Option<Condition>, Block, usize, Vec<Trivia>)> -> usize -> Expr ! mut scrutinee + panic @ rows shared, end owned
hash vh1:6521e88973597e16cab995ea97ae2621eec0b97a94348c23f2d4340c6d645574 one_scrutinee
hash vh1:cb11b9a6fd86eeaacc8fbe0235137726baaa0c07a04bdc6d3d0ef69a3385848b match_rows
