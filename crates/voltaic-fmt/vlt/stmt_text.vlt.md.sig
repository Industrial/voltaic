# voltaic interface 1.0 — generated, do not edit
edition 4.0
stmt_text : &Stmt -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmt owned, indent owned, source owned
stmts_text : &[Stmt] -> usize -> &str -> String ! mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmts shared, indent shared, source shared
binding_run_head : &Stmt -> &str -> &str -> Option<usize> ! none @ stmt shared, printed shared, source shared
column_targets : &[Option<usize>] -> Vec<usize> ! mut at + mut end + mut j + mut out + diverge @ heads shared
stmt_parts : &Stmt -> usize -> &str -> (String, Option<String>) ! none + mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmt shared, indent owned, source owned
stmt_line : &[Stmt] -> usize -> &Stmt -> usize -> &str -> (String, Option<String>) ! none + mut at + mut back + mut end + mut i + mut j + mut out + mut widest + diverge @ stmts shared, at shared, stmt owned, indent owned, source owned
ends_in_record : &Expr -> bool @ e shared
opens_with_operator : &Expr -> bool @ e shared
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
hash vh1:03689eef2a441fc8b2223bf12fd09952bbb35373a535396f05ae27454adffdbb stmt_text
hash vh1:4007fa176b49ef46f7ef3d8f6234fb3f0f7c7480405a8d58089fda949f570571 stmts_text
hash vh1:ce2bab5f39aa7e5b4c5b54e7fd0a226da509f87a6040727f9d9ca2242f5dec4a binding_run_head
hash vh1:1beebe2069883de60dcf84419fa20362467f2ee2b7169bf23519ae9b529149e0 column_targets
hash vh1:0a475409b74398c6c7ee54fe00356d170860f0e339f67eb6807177dd70100896 stmt_parts
hash vh1:408bfcde75988c2f482bbaceb2279c31d6f796921486fd9b8a74a1ffa8c799b7 comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:491d768ddfe3d234b710d5050474ed89fc26000c32406e51e9880473f9549aba binding_head
hash vh1:ccddfebfdc2a70181b66c00dd19ec0298df86c60bfede5fea5778bc793b8a53a binding_text
hash vh1:2e345db6589d578e8f81b1d34e7b59ffc59783812c17739002b6c625112a9464 block_text
hash vh1:9cb407b5b183cd82bbd470b1242a4d1b4dc4d34a24c5c2085095336813ae0ab3 case_text
hash vh1:21fc4086f5ddca679c02dc03aac21c7bd0ea4d5d5e410bc4feef4e15c2bef51f on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:570541b049ea8f32df55b8cb642b188dcb327e7b3a16d12578c1fbdc586b2938 handler_text
hash vh1:e08ca25e0b4e5d8c43fcbb2847a4eaafc325021fc8e6637ea6c2152f68b737d4 code_text
hash vh1:f050df073b458984d265d32e5e05ce2c8b76129916ccdf50697c03cb55ac7736 condition_text
hash vh1:2c7d18502ed5fe3b7e68695cea394afe627fa830e4447cdede8cc0f813564b7c ladder_text
hash vh1:2a9d0a4b7b7015a6ad735a677d30862c2fe239421dfba72eb228986ace4d8c89 ladder_rows
hash vh1:e1bdfcc02d4a29924c9770864a9a2aff8b949e57d0339d6ade4090e17c0aacb4 ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:e44f3b007d0a3be3459f23f02f85e95abb7ee351138b370bc5d7ae2c8d196520 trivia_text
hash vh1:5565c8fb67ab25b7fcb80113eb6b3d5d73d0d4bd07983e49324a4fd95676bad1 attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
