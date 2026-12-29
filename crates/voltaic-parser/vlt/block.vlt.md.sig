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
fold_cursor_loops : Vec<Stmt> -> &Parser -> Vec<Stmt> ! mut i + mut rest + diverge @ stmts shared, p shared
cursor_loop : &Stmt -> &Stmt -> &[Stmt] -> &Parser -> Option<Stmt> ! none + mut rest @ first shared, second shared, after shared, p shared
lone_break : &Block -> bool @ block shared
steps : &Expr -> &str -> bool @ value shared, cursor shared
unit_arguments : &[Expr] -> bool @ args shared
next_binder : &Pattern -> Option<Ident> ! none @ pattern shared
unused_after : &[Stmt] -> &str -> &Parser -> bool @ after shared, cursor owned, p shared
unwrap_into_iter : &Expr -> (Expr, bool) @ value shared
hash vh1:8cbdee6313d62d5e3199333644a126558b4d5828b69fce5533d2bd6e3362cf2f names_the_retired_if
hash vh1:ff57ecbea8eff33a4f3109434d1b9fe154fb3cdf4bd15dda4fc771dcbeff7875 retired_if
hash vh1:d28cf27f58e915580a3925299d1c68a186ee19a822fa3012dba917541472c180 arm_body
hash vh1:18d6b20f23c962ddbd6d45bed31b2647153cd1e50a01b203c62b8c9b3a387cb5 bind_block
hash vh1:66b878f1c8cf152d358d1bff1e4482acb24d24e3bf669c78b54e23dea568b3a1 block_expr
hash vh1:3804788f3bb95bd3ac4e5ce4a9d77c15ebc9493b7ca2ab53e3eb811dd4b1ed6d settle_arm
hash vh1:c39c189fc8ce949a0d6e6c7a305e41c463ac35389bacd4e102e5b9fdfa13732d names_the_retired_case
hash vh1:4916ff28ca189ec820d1602bf5d63941eecfda13902ae8de610116bc3fa10626 retired_case
hash vh1:1e3ddd129a3abb21a708fd0365a0b56bf8ba928bae8ba553fbe9750372656220 check_callback_tails
hash vh1:e3908b654d1fbd50171c8078ff52083240cd26b78d5b7e0ad3386dbacf39b7d2 ladder_condition
hash vh1:3a59817e94bef1799a80c4b48dd4d65d45c6a8e487c8e8583877471cad2f340b condition_operand
hash vh1:a19e44d6f20cbcd06c5d732958fcbe8fbdab44ad5dfd8e78e22ea00bf90bff9a control_flow
hash vh1:c09c26aa0304d1067796326548379f4bfef434c5196cf2da083065e94c075662 holds_a_pattern_test
hash vh1:5a90a983684365664e8619ca5a11e78d6ea9fd457854e778cd7b2c3006899d01 modified_block
hash vh1:8ffc25a685aaf81dbf3107ec5f80c42b46269eefcdef9148d86603e84279c55d else_yields_a_value
hash vh1:99d924f06f461088b0a478fe6fd1ee3ad55148c9ff53674059bc32ff04dd1f38 value_with_else
hash vh1:12daa25bec6f35ce0aea7f580d15969254bb7837cf84809473b8fc49e5e94300 qualifiers
hash vh1:2aa2a8d20a00b954e34c6ff0ffd743d2c53066b361e54a8a551e6481c84ce839 reaches_a_draw_arrow
hash vh1:1df9a873c172c76153e60742af756218bb5990bcc838b0e690e79af834e2186a reaches_a_fat_arrow
hash vh1:c0987aec80a0d7d995672899c533b8cbe8a4bf79b09fc442915c3e8b7423e233 return_in_tail
hash vh1:795cc9c07f9a4724a147c15240b8cdae2162ea94446c18c502e812b377c2df1e stmt
hash vh1:63d5a30643b711d744773283966130fb2520b63b33c4f878cd6bdd3f29211af7 fold_cursor_loops
