# voltaic interface 1.0 — generated, do not edit
edition 4.0
stmt_text : &Stmt -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmt owned, indent owned, source owned
stmts_text : &[Stmt] -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmts shared, indent shared, source shared
binding_run_head : &Stmt -> &str -> &str -> Option<usize> ! none @ stmt shared, printed shared, source shared
column_targets : &[Option<usize>] -> Vec<usize> ! mut at + mut end + mut j + mut out + diverge @ heads shared
stmt_parts : &Stmt -> usize -> &str -> (String, Option<String>) ! none + mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmt shared, indent owned, source owned
stmt_line : &[Stmt] -> usize -> &Stmt -> usize -> &str -> (String, Option<String>) ! none + mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmts shared, at shared, stmt owned, indent owned, source owned
owned_member : &Expr -> &str -> bool @ e shared, source owned
absorbed : &[Stmt] -> usize -> &str -> bool ! mut back + diverge @ stmts shared, at shared, source shared
comment_text : &Option<Trivia> -> Option<String> ! none @ trailing shared
aligned_text : &[(String, Option<String>)] -> String ! mut widest @ lines shared
last_width : &str -> usize @ text shared
binding_head : &Binding -> usize -> &str -> String @ binding shared, indent shared, source shared
binding_text : &Binding -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ binding shared, indent shared, source shared
bracketed_binder : &str -> bool @ text shared
block_text : &Block -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ block shared, indent owned, source owned
case_text : &Expr -> &[CaseArm] -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ scrutinee shared, arms shared, indent owned, source shared
on_its_row : &Expr -> bool -> bool @ expr shared, commented_last shared
aligned_rows : &[(String, Option<String>)] -> String @ rows shared
compound_op : &BinaryOp -> bool @ __vlt_a0 shared
pure_place : &Expr -> bool @ expr shared
compound_text : &Expr -> &Expr -> usize -> &str -> Option<String> ! none @ target shared, value shared, indent shared, source shared
handler_text : &Block -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ body owned, indent shared, source owned
handler_word : &str -> usize -> &str @ source shared, at shared
code_text : &Expr -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ expr shared, indent owned, source owned
condition_text : &Condition -> usize -> &str -> String @ condition shared, indent shared, source shared
assign_sigil : &Expr -> &Expr -> &str @ target shared, value shared
joined_by_and : Span -> Span -> bool @ left shared, right shared
operand_span : &ConditionOperand -> Span @ __vlt_a0 shared
ladder_text : &Expr -> usize -> &str -> String ! diverge @ expr shared, indent shared, source shared
ladder_rows : &Expr -> usize -> &str -> &mut Vec<(String, Option<String>)> -> () ! diverge @ expr shared, indent owned, source owned, rows shared
ladder_arm : &Block -> bool -> usize -> &str -> String @ body owned, last owned, indent owned, source owned
chained_row : &Block -> Option<&Expr> ! none @ block shared
indent_text : usize -> String @ indent owned
label_text : &Option<String> -> String @ label shared
trivia_text : &Trivia -> usize -> String @ trivium shared, indent shared
attribute_line : &str -> bool -> &str -> Span -> String @ pad shared, inner shared, text shared, span shared
dotted_head : &str -> &str -> String @ spelled shared, body shared
with_marker : &str -> &str -> &str -> String @ pad shared, marker shared, text shared
hash vh1:dc2127e42c6eb436547093a2859563d501fcd189a0f66b6d5ea186438a161c11 stmt_text
hash vh1:e1c5e161a785c5a76ef84eea0dd3b412fd3045cb182a45eec9dfbdd3e3a788d7 stmts_text
hash vh1:a81151107705528287d8b8767c7618452a6cba996025629ee8a5b7e14fe96805 binding_run_head
hash vh1:1beebe2069883de60dcf84419fa20362467f2ee2b7169bf23519ae9b529149e0 column_targets
hash vh1:6fb38fb8c6800070bbdd99fa5a197835035fe8955656d2e33c564da13396ea0a stmt_parts
hash vh1:b703ad3f83212d0bbdb581757846e1bbf8b551102466cc62aa46e071ab0a8801 comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:0ec2b6815c5676393a41bf57db9bafec43497ae9276da93b52fdd9e4d7327b69 binding_head
hash vh1:a1ec8cc61c3f39bfac57a1a60fda19e4db9a6ff112237bbc5bb67887a0214abc binding_text
hash vh1:0457c9a8519e92abf29774fc39cbdbdc4e029d99d512c10d36672ab7d361acb7 block_text
hash vh1:d7281d7f16f36523489707f7420386437c635e51a761e66e720f95e77807fe87 case_text
hash vh1:21fc4086f5ddca679c02dc03aac21c7bd0ea4d5d5e410bc4feef4e15c2bef51f on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:f3e8c874e1635a641ed53bc43382595ea638db93400830680abdc9da9f0eabee handler_text
hash vh1:70aaae1af1545355e9fdda57050d37435b5d4010bae65dccd8c9e2b2200d99e3 code_text
hash vh1:cbaab7089aaa0cb6f03b4fcc1d823777aafcdc865766b0625e1a7222b2ee7453 condition_text
hash vh1:e89d9ef8f4726eb587889934e6524ec73239c41f536c369c5bd7cdcd0ee5a049 ladder_text
hash vh1:0d20e90dd8e2129ab6e12949370dbe2a26392c066c6ad55758f54eca1b5a7017 ladder_rows
hash vh1:1313b97c1c7a06a8e19fa79ddf730dc1414c7024945179f79588dcdba2d0ab5f ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:07bec520d8bcf4c975f9731da731ca2d217d78e04e3f484df4ed05b19460e883 trivia_text
hash vh1:92450e66211d7b4eb9e790fbe027b719a36ced2f500224fe0aeb5cc2a2b27446 attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
