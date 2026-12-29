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
hash vh1:83c223c9a6bb127c32e3d82980869be6ec7d88d01f995b9be3e771d5a593cc72 stmt_text
hash vh1:4657876c037a18c7de7c40b498c560e11774a35d87717777ed8ee2e633dbc478 stmts_text
hash vh1:98744837dd772d51608a0cc28cb1f7e49dc326f58e23e402bdc65adc5fa0dd5d binding_run_head
hash vh1:1beebe2069883de60dcf84419fa20362467f2ee2b7169bf23519ae9b529149e0 column_targets
hash vh1:c1c42062d6941745dcfbdde9bb8122896b26613d0b30d0e4a2c7ce4e75346796 stmt_parts
hash vh1:6aeb97d325d279b0d1c7cd56c63bd49b42d98d83f3bc75f6be686daec96d217f comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:6f4b05b5a86bdaf9e11b9f60c4bba700f10df64553a3ae11539f60ef7ac381d6 binding_head
hash vh1:841aa643efa9ab51db15a56ea1ca41bccc2014a58873921925869cd0562b91df binding_text
hash vh1:d4c2bc7370237fe1fa638a1bdddf7bc7e81405120d6ab8008ccaab4c3493fd4b block_text
hash vh1:5a9059459a37dd77e466d647eeee5f91639ffd887a7b6f6e1539ab5e245b0023 case_text
hash vh1:b78d7dd59cb92bcb286fee59ea536f2f1bafe366d6279fd8b1a42751b8636d60 on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:dc01fe8f4e74543bb155f7fa7b4bb4817f63b994e144b188c78c45d07cb265df handler_text
hash vh1:825e3df92a0642b9141369ce86d3b73fc3a64c9037c3e3e86aa145967b6e9a15 code_text
hash vh1:af555a2951482e7866e16efe359ae00363290f9b5cb5d4ba7399468efd663ecd condition_text
hash vh1:dcd880fd05d2659c2ec9e65621419c8af59c45c0b2c807461a1d3a04e011f76d ladder_text
hash vh1:a2b9a5296d1993cdfca4db34e4ff383bd8c28ca6785f1d1283a088f354f7fe54 ladder_rows
hash vh1:84ce90d138a5d2cb6d013883ad56899c095e2c81c26d9f4268a0dc4e446c4386 ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:1cc1135565afba3ebf63e0508f117c03ba72c802593819571f07e6b6b0fc8274 trivia_text
hash vh1:c63de0813a3adc23c5c8e91f4ef0c1cd36b5b00f442bdfac8bb54a12679c204a attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
