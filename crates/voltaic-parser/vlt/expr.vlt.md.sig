# voltaic 2 signature sidecar — generated, do not edit
application : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p owned
has_no_fields : &Expr -> bool ! diverge @ __vlt_a0 shared
field_of_a_closure : &Expr -> Option<Span> ! none + diverge @ e shared
atom : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p shared
argument : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p shared
binary_op : &mut Parser -> Option<BinaryOp> ! none @ p shared
digit_precedence : &str -> Option<u8> ! none @ __vlt_a0 shared
operator_chains : &Parser -> &Ident -> bool @ p shared, spelling shared
previous_comparison : &Expr -> BinaryOp -> Option<(BinaryOp, Expr)> ! none @ lhs shared, next shared
unchainable : BinaryOp -> BinaryOp -> Span -> ParseError @ before shared, next shared, at owned
at_pipe : &Parser -> bool @ p shared
retired_pipe : &Parser -> ParseError @ p shared
opens_an_indented_body : &Parser -> bool @ p shared
retired_try : &Parser -> ParseError @ p shared
retired_composition : &Parser -> Option<ParseError> ! none @ p shared
retired_coalesce : &Parser -> Option<ParseError> ! none @ p shared
refused_turbofish : &Parser -> Option<ParseError> ! none @ p shared
retired_catch : &Parser -> Option<ParseError> ! none @ p shared
unbracketed_typed_parameter : &Expr -> &str -> &TokenKind -> bool @ lhs shared, ty shared, next shared
ends_a_pattern_run : &Parser -> bool @ p shared
names_a_binder : &str -> bool @ name shared
parse_expr : &mut Parser -> u8 -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p owned, min shared
parse_spine : &mut Parser -> Result<Vec<TypeExpr>, ParseError> ! fail ParseError + diverge @ p shared
postfix : &mut Parser -> Expr -> Result<Result<Expr, Expr>, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p unique, lhs owned
takes_a_bang : &Expr -> bool @ __vlt_a0 shared
bang_call : Expr -> Span -> Span -> Expr @ lhs shared, span owned, bang owned
is_bang_call : &Expr -> bool @ e shared
glued_mode : &Parser -> Option<Ident> ! none @ p shared
prefix : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p owned
opens_a_bare_lambda : &Parser -> bool @ p shared
starts_an_argument : &Parser -> bool @ p shared
word_ahead : &Parser -> &str -> bool @ p shared, word shared
starts_an_operand : &TokenKind -> bool @ kind shared
word_power : &Parser -> Option<(BinaryOp, u8, u8)> ! none @ p shared
starts_argument : &TokenKind -> bool @ __vlt_a0 shared
unary_op : &mut Parser -> Option<UnaryOp> ! none @ p shared
user_rung : &Parser -> Option<(Ident, Fixity, u8, u8, String, u8)> ! none @ p shared
group : &mut Parser -> usize -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p shared, start owned
opens_a_borrow : &Parser -> bool @ p shared
opens_a_hole : &Parser -> bool @ p shared
hole : &mut Parser -> Result<Expr, ParseError> ! fail ParseError @ p shared
glued_name : &Token -> bool @ t shared
opens_a_list_argument : &Parser -> &Expr -> bool ! mut at + mut depth + diverge @ p shared, head shared
brackets_a_list : &Parser -> bool ! mut at + mut depth + diverge @ p shared
ABOVE_AND_AND : u8
IS_POWER : u8
CAST_POWER : u8
MODE_NAMES : &[&str]
