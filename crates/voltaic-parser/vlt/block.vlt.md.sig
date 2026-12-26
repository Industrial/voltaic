# voltaic 2 signature sidecar — generated, do not edit
names_the_beginner_let : &Parser -> bool @ p shared
names_the_beginner_match : &Parser -> bool @ p shared
names_the_retired_until : &Parser -> bool @ p shared
names_the_retired_for : &Parser -> bool @ p shared
names_the_retired_while : &Parser -> bool @ p shared
names_the_retired_if : &Parser -> bool @ p shared
retired_if : &Parser -> ParseError @ p shared
names_the_retired_guard : &Parser -> bool ! mut depth + mut i + mut tested + diverge @ p shared
arm_body : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut depth + mut i + mut tested + diverge @ p shared
inline_exit : &mut Parser -> Result<Option<Expr>, ParseError> ! fail ParseError + mut depth + mut i + mut tested + diverge @ p shared
bind_block : &mut Parser -> usize -> Result<Expr, ParseError> ! fail ParseError + mut depth + mut i + diverge @ p owned, start owned
block_expr : &mut Parser -> Option<String> -> usize -> Result<Expr, ParseError> ! fail ParseError @ p shared, label owned, start owned
settle_arm : Expr -> Option<Trivia> -> (Expr, Option<Trivia>) @ body shared, trailing owned
settles : &Block -> &Option<Trivia> -> bool @ block shared, trailing shared
collapses : &Expr -> bool @ expr shared
names_the_retired_case : &Parser -> bool ! mut i + mut last_of + diverge @ p shared
retired_case : &Parser -> ParseError @ p shared
check_callback_tails : &Program -> Vec<ParseError> @ program shared
ladder_condition : &mut Parser -> Result<Condition, ParseError> ! fail ParseError + mut depth + mut i + panic + diverge @ p owned
condition_operand : &mut Parser -> Result<ConditionOperand, ParseError> ! fail ParseError + mut depth + mut i + panic + diverge @ p owned
opens_a_handler : &Parser -> bool @ p shared
opens_a_handled_do : &Parser -> bool ! mut depth + mut i + diverge @ p shared
handler_scope : &mut Parser -> usize -> Result<Expr, ParseError> ! fail ParseError @ p shared, start owned
control_flow : &mut Parser -> Result<Option<Expr>, ParseError> ! fail ParseError + mut depth + mut i + mut tested + diverge @ p owned
holds_a_pattern_test : &Parser -> bool -> &TokenKind -> bool ! mut depth + mut i + diverge @ p shared, one_operand shared, marker shared
joins_a_condition : &Parser -> usize -> bool @ p shared, at shared
modified_block : &mut Parser -> Keyword -> usize -> Result<Expr, ParseError> ! fail ParseError @ p shared, kw shared, start owned
else_yields_a_value : &Parser -> bool ! mut depth + mut i + diverge @ p shared
leaves : &TokenKind -> bool @ __vlt_a0 shared
value_with_else : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut p @ p unique
draws_a_pattern : &Parser -> bool ! mut depth + mut i + diverge @ p shared
pattern_draw : &mut Parser -> Result<Qualifier, ParseError> ! fail ParseError + diverge @ p shared
matches_every_element : &Pattern -> bool ! diverge @ __vlt_a0 shared
qualifiers : &mut Parser -> Result<Vec<Qualifier>, ParseError> ! fail ParseError + mut depth + mut i + diverge @ p shared
draws : &Qualifier -> bool @ __vlt_a0 shared
reaches_a_draw_arrow : &Parser -> bool ! mut depth + mut i + diverge @ p shared
reaches_a_fat_arrow : &Parser -> Option<Span> ! none + mut depth + mut i + diverge @ p shared
return_in_tail : &Block -> Vec<ParseError> @ block shared
stmt : &mut Parser -> Result<Stmt, ParseError> ! fail ParseError + mut depth + mut i + mut tested + diverge @ p shared
fold_cursor_loops : Vec<Stmt> -> &Parser -> Vec<Stmt> ! mut i + mut rest + diverge @ stmts shared, p shared
cursor_loop : &Stmt -> &Stmt -> &[Stmt] -> &Parser -> Option<Stmt> ! none + mut rest @ first shared, second shared, after shared, p shared
lone_break : &Block -> bool @ block shared
steps : &Expr -> &str -> bool @ value shared, cursor shared
unit_arguments : &[Expr] -> bool @ args shared
next_binder : &Pattern -> Option<Ident> ! none @ pattern shared
unused_after : &[Stmt] -> &str -> &Parser -> bool @ after shared, cursor owned, p shared
unwrap_into_iter : &Expr -> (Expr, bool) @ value shared
