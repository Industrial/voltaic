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
hash vh1:95da80573721152b6e2a72a1e88665e07984b94bc5b9e11a4312722406dcff54 stmt_text
hash vh1:74494d5eec82bf12127cc580d59e29033e9b3e0470820f4e0bd0ad89d7df96c9 stmts_text
hash vh1:408258fd953db9b609639750ac1457d75adf3c0b084703976b491e49141a61fb binding_run_head
hash vh1:1beebe2069883de60dcf84419fa20362467f2ee2b7169bf23519ae9b529149e0 column_targets
hash vh1:bf2f1746cd62fe44e79baef0dd9be118ed6b88dc39b7b8d8ea88c47130a4321b stmt_parts
hash vh1:b703ad3f83212d0bbdb581757846e1bbf8b551102466cc62aa46e071ab0a8801 comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:2b9f958fc41b058f5a00d482bd8abfd0363d2366a100da9bd8c2941c6e1337f4 binding_head
hash vh1:0ef88baf0db10f1b853e2de7e752dab18986dc102e9bf214ab70e19695041f24 binding_text
hash vh1:ab2e5b8f0337dbf5beef4984f01e00ae16c808095ac8f7d92254a0f59a1fa836 block_text
hash vh1:dbeed022cddb70a9273f45b2507649c4ee129180cb7832cba6fc6eca3a5bea6b case_text
hash vh1:b78d7dd59cb92bcb286fee59ea536f2f1bafe366d6279fd8b1a42751b8636d60 on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:421e3258b38c3264789354b5fa4c7b91df87cb996b96ea2272ed370e73fb5a5c handler_text
hash vh1:9d337e30fff3070d1311debf22e13e1796b90ff3f6d89729e293e20d06e79402 code_text
hash vh1:842ec71add027edf949ef7591a94411fe77e0475bf46dc3370c8e80b0270ab55 condition_text
hash vh1:1e7fa4521c9f4e9bceda1525240de32f81bb6b8703c79ac4d5cf16addc783772 ladder_text
hash vh1:9d1bb2377e99c080c519d2cee78bef3cdd3f2fb606ec7926f6897ee63e61fdec ladder_rows
hash vh1:528e61854b88ea6dbcdf4fea5bb2a3082568de4f68a130b99bd2d059b3e16195 ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:07bec520d8bcf4c975f9731da731ca2d217d78e04e3f484df4ed05b19460e883 trivia_text
hash vh1:92450e66211d7b4eb9e790fbe027b719a36ced2f500224fe0aeb5cc2a2b27446 attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
