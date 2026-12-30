# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
fold_cursor_loops : Vec<Stmt> -> &Parser -> Vec<Stmt> ! mut depth + mut floor + mut i + mut on_head + mut rest + diverge @ stmts shared, p shared
cursor_loop : &Stmt -> &Stmt -> &[Stmt] -> &Parser -> Option<Stmt> ! none + mut depth + mut floor + mut on_head + mut rest @ first shared, second shared, after shared, p shared
lone_break : &Block -> bool @ block shared
steps : &Expr -> &str -> bool @ value shared, cursor shared
unit_arguments : &[Expr] -> bool @ args shared
next_binder : &Pattern -> Option<Ident> ! none @ pattern shared
unused_after : &[Stmt] -> &str -> &Parser -> bool @ after shared, cursor owned, p shared
bound_outside : &[Token] -> &str -> usize -> bool ! mut depth + mut floor + mut on_head @ toks shared, name shared, from shared
unwrap_into_iter : &Expr -> (Expr, bool) @ value shared
hash vh1:973b93096c37bfefa55429590bca4a79edce7d0d2008d932186eb62f22cd3b73 names_the_retired_if
hash vh1:bd20d8ca905cdb23d9e386b95286a8da7fedc760e3dcb65900b7baa25f9e15f4 retired_if
hash vh1:e4a94db631025a8ecbfbe0d2aa3b7cff9ead6917863da342e14056837eceb2af arm_body
hash vh1:c3cac0f3e343df4fd7706579ae00c2f3ef82dc9427b59e9239f2284117c22bce bind_block
hash vh1:7ecf86b3bbd0a7f910c26fb9ff342f2d1b542adf1425819d2e03630f0a460202 block_expr
hash vh1:2274770e872f5f8668af0900406b8d36984c3ac7598daa39c0a47943b2e88666 settle_arm
hash vh1:3583c1c9a5c35727cc117b8989ca44f1f6f77e46c592e4fd47c0b93bb1ae0939 names_the_retired_case
hash vh1:b0f34c16acd5efc79741b89278c13aae0c7d5b22ef54fb129ef36c166cc59419 retired_case
hash vh1:de58a89481b74ddb27c642328cc563e869d49bd445ae85de50ede05bddfa82af check_callback_tails
hash vh1:7b6695143a1c91213ed2486490917977b61e715f28dc438c36bfdfbe4987bcb1 ladder_condition
hash vh1:402b5225a106b1867c9571651fd4aa5fce0a9bda286f166a05c4e7e48e2bd74d condition_operand
hash vh1:c5bdd1882596fff34336368f02df84960574791c81113097fc5a0de31f112b6b control_flow
hash vh1:8bd198515045332284bf6aa116a3d446cfb0f0cb56b730424c5071f76026f1fb holds_a_pattern_test
hash vh1:77925bb4c3957a60d5bec2f975d8e7ba13af5041e8c88eece6d73d8913f88fad modified_block
hash vh1:a737d3b797f4b6f89fb62ec2d7a3837e45fe44362beab3a8b6d6d183908b38ce else_yields_a_value
hash vh1:10eb0bacbe7de62c25850c3588bc32cd523cd99c07b992616f0c13033bb0a587 value_with_else
hash vh1:ef27cbaa7facf511c786e66c4a023fc371d7755114ca237000b32b74fee464c8 qualifiers
hash vh1:7bed7e5721c4706ec5487b439699573271dce46a886b9ae7c20e3386510b7816 reaches_a_draw_arrow
hash vh1:d49a6cebb53de86ed5b188e4aa6f3d5b13add9d41ebc628b5cdb1bb5ea93c05b reaches_a_fat_arrow
hash vh1:43426820fb0791b214a5146e843ecb64fa26e17cf1bd3a002d890d77bda33ae6 return_in_tail
hash vh1:0ce1ce1938b5bd9755384420c76efa98154c9d8c6061a48e88789bcc886dc925 stmt
hash vh1:1c0ba1b35cf91783eef36a017a7f9b4bbe4d199b5606f3fa6a7ce3ccd0e8464c fold_cursor_loops
