# voltaic interface 1.0 — generated, do not edit
edition 4.0
stmt_text : &Stmt -> usize -> &str -> String ! mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ stmt owned, indent owned, source owned
stmts_text : &[Stmt] -> usize -> &str -> String ! mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ stmts shared, indent shared, source shared
binding_run_head : &Stmt -> &str -> &str -> Option<usize> ! none @ stmt shared, printed shared, source shared
column_targets : &[Option<usize>] -> Vec<usize> ! mut at + mut end + mut j + mut out + diverge @ heads shared
stmt_parts : &Stmt -> usize -> &str -> (String, Option<String>) ! none + mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ stmt shared, indent owned, source owned
comment_text : &Option<Trivia> -> Option<String> ! none @ trailing shared
aligned_text : &[(String, Option<String>)] -> String ! mut widest @ lines shared
last_width : &str -> usize @ text shared
binding_head : &Binding -> usize -> &str -> String @ binding shared, indent shared, source shared
binding_text : &Binding -> usize -> &str -> String ! mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ binding shared, indent shared, source shared
bracketed_binder : &str -> bool @ text shared
block_text : &Block -> usize -> &str -> String ! mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ block shared, indent owned, source owned
case_text : &Expr -> &[CaseArm] -> usize -> &str -> String ! mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ scrutinee shared, arms shared, indent owned, source shared
on_its_row : &Expr -> bool -> bool @ expr shared, commented_last shared
aligned_rows : &[(String, Option<String>)] -> String @ rows shared
compound_op : &BinaryOp -> bool @ __vlt_a0 shared
pure_place : &Expr -> bool @ expr shared
compound_text : &Expr -> &Expr -> usize -> &str -> Option<String> ! none @ target shared, value shared, indent shared, source shared
handler_text : &Block -> usize -> &str -> String ! mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ body owned, indent shared, source owned
handler_word : &str -> usize -> &str @ source shared, at shared
code_text : &Expr -> usize -> &str -> String ! mut at + mut end + mut i + mut j + mut out + mut widest + diverge @ expr shared, indent owned, source owned
condition_text : &Condition -> usize -> &str -> String @ condition shared, indent shared, source shared
assign_sigil : &Expr -> &Expr -> &str @ target shared, value shared
joined_by_and : Span -> Span -> bool @ left shared, right shared
operand_span : &ConditionOperand -> Span @ __vlt_a0 shared
ladder_text : &Expr -> usize -> &str -> String ! diverge @ expr shared, indent shared, source shared
ladder_rows : &Expr -> usize -> &str -> &mut Vec<(String, Option<String>)> -> () ! diverge @ expr shared, indent owned, source owned, rows shared
ladder_arm : &Block -> bool -> usize -> &str -> String @ body owned, last shared, indent owned, source owned
chained_row : &Block -> Option<&Expr> ! none @ block shared
indent_text : usize -> String @ indent owned
label_text : &Option<String> -> String @ label shared
trivia_text : &Trivia -> usize -> String @ trivium shared, indent shared
attribute_line : &str -> bool -> &str -> Span -> String @ pad shared, inner shared, text shared, span shared
dotted_head : &str -> &str -> String @ spelled shared, body shared
with_marker : &str -> &str -> &str -> String @ pad shared, marker shared, text shared
hash vh1:bf848de234ef0401a8e577475df2950ed1a91d3dbdd018a682101846000eb647 stmt_text
hash vh1:591bb684d623c42f1399357255a93163980def0c0ce08b57fc5cbed1377fc0c8 stmts_text
hash vh1:98744837dd772d51608a0cc28cb1f7e49dc326f58e23e402bdc65adc5fa0dd5d binding_run_head
hash vh1:1beebe2069883de60dcf84419fa20362467f2ee2b7169bf23519ae9b529149e0 column_targets
hash vh1:5c344d16bd8a8ef101dad0a07e58b992f8a9ce08677c443f252eb4c23226a081 stmt_parts
hash vh1:b703ad3f83212d0bbdb581757846e1bbf8b551102466cc62aa46e071ab0a8801 comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:6f4b05b5a86bdaf9e11b9f60c4bba700f10df64553a3ae11539f60ef7ac381d6 binding_head
hash vh1:7a6bfdb3c81e2057b769bbcf53febc9c5a8988f756443fb2a4ca3344acd862e6 binding_text
hash vh1:a129f041c2a86e77687bdb4ceb545e660e9c707cf5abd5149d2940bd5b6c5e29 block_text
hash vh1:92c8dda2a6f25a0aab757c9dff10a105a7493bf2c041a97f1308d552def9f04f case_text
hash vh1:b78d7dd59cb92bcb286fee59ea536f2f1bafe366d6279fd8b1a42751b8636d60 on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:0fc0398d431948903b64b0b1d7d390d130846c174de9d4af519b5caf996ad840 handler_text
hash vh1:a57afa51d74645e5ad6eece142cf5691700b650ad445f76d8987f7e9d3a7c2dd code_text
hash vh1:02dad11cbb36919899c115e2a1df2fab5f61384a1105d481da5ab6305ea0a9e6 condition_text
hash vh1:cf7340928c9191ddd5f178e3a10ab4be6de236ec70cb27b663a084ff7cd83e5b ladder_text
hash vh1:f6ef58738a7f80864646b37d55241ec8eb92120f1377906b5ae801530c1440fe ladder_rows
hash vh1:9c30111e0431a1b4c9e2ac85b9f6705cde1fb8d87c21c8ce83ef97d6d0259830 ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:07bec520d8bcf4c975f9731da731ca2d217d78e04e3f484df4ed05b19460e883 trivia_text
hash vh1:92450e66211d7b4eb9e790fbe027b719a36ced2f500224fe0aeb5cc2a2b27446 attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
