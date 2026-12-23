# voltaic 2 signature sidecar — generated, do not edit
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
