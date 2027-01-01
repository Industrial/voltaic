# voltaic interface 1.0 — generated, do not edit
edition 4.0
lower : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store shared, outcome owned
lower_site : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
refusal : Span -> String -> String -> Unresolved @ span owned, shown owned, help owned
zipped : BinaryOp -> Expr -> Expr -> Span -> Expr @ base shared, left shared, right shared, at owned
arrays : BinaryOp -> Expr -> Expr -> &str -> Span -> Expr @ base shared, left shared, right shared, length owned, at owned
scaled : BinaryOp -> Expr -> Expr -> Option<&str> -> bool -> Span -> Expr @ base shared, left owned, right owned, length shared, scalar_left shared, at owned
from_fn : &str -> Expr -> Span -> Expr @ length shared, each shared, at owned
element : &str -> Span -> Expr @ array owned, at owned
matched : Expr -> Pattern -> Expr -> Span -> Expr @ scrutinee owned, pattern owned, body owned, at owned
block : Vec<Expr> -> Span -> Expr @ exprs shared, at owned
lambda : &str -> Expr -> bool -> Span -> Expr @ param owned, body owned, is_move owned, at owned
call : Expr -> &str -> Vec<Expr> -> Span -> Expr @ recv owned, method owned, args owned, at owned
field : Expr -> &str -> Span -> Expr @ recv owned, member owned, at owned
binop : BinaryOp -> Expr -> Expr -> Span -> Expr @ op owned, lhs owned, rhs owned, at owned
borrowed : Expr -> Span -> Expr @ operand owned, at owned
grouped : Expr -> Span -> Expr @ operand owned, at owned
atomic : &Expr -> bool @ __vlt_a0 shared
binder : &str -> Span -> Pattern @ text owned, at owned
var : &str -> Span -> Expr @ text owned, at owned
name : &str -> Span -> Ident @ text shared, at owned
Plan.shapes field
Plan.refused field
hash vh1:a815570a6acb9ec7548efff6a06575a55b1a102ff4e012d633856ac5b365a457 Found
hash vh1:401e31d9647ae7dab2ebb912c090b29cfeab80bb87c7bfdff6be6f878d0e9868 Plan
hash vh1:3c97c36d3a47ff5a0c5a7906a5e3861a99bfc61b79c0311be1f3e9d3f7576ec6 lower
hash vh1:a7e03970a8e9e52472236d642a3f0583746bf1caa582c6a2844382aefcc5b481 lower_site
