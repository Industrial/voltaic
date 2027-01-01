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
hash vh1:e96d835a8cbe1579edfa9f35955191ec48e775cbe54d22acabc58e1e6abd61a0 stmt_text
hash vh1:1be8d3c80ca024e8777c34e9fce0f2ffb33eaaaafaa2a179f13601b4a406881e stmts_text
hash vh1:ce2bab5f39aa7e5b4c5b54e7fd0a226da509f87a6040727f9d9ca2242f5dec4a binding_run_head
hash vh1:1268c0cd4f7e012d84aeae582db2c460c8ec8064c1802631e94fd8f415bfd8ec column_targets
hash vh1:aefc402c7a80038993003bcb9426ae3569f005c7659c58dfc6047187ab2f6db7 stmt_parts
hash vh1:408bfcde75988c2f482bbaceb2279c31d6f796921486fd9b8a74a1ffa8c799b7 comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:491d768ddfe3d234b710d5050474ed89fc26000c32406e51e9880473f9549aba binding_head
hash vh1:5ccaf01ebd08584272f682a6afaca8901706bcd3e7f8743e14e1b9e79d484daf binding_text
hash vh1:b5d5a470ba840791df3a7ab581f308229647c769a5a153fa17746521c6189492 block_text
hash vh1:f39dff5977175a372be0f6cc2103e1b82acf33b3bb8cbbcea1847f9aac6e00a0 case_text
hash vh1:21fc4086f5ddca679c02dc03aac21c7bd0ea4d5d5e410bc4feef4e15c2bef51f on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:4a2ae6abd0d91ee6bfe263d42504a22193b7bdde5808d46a7f29918cd1625250 handler_text
hash vh1:3b1cd83083808f924980a8f125e08c2c2102f37b9c39ec8c0b1dc6337a5859b6 code_text
hash vh1:7fc8329be8f1e545645b3cb37b253fc166e616f0afbe7fce28b2775df93b47f4 condition_text
hash vh1:e642f47653f6251edd196a84c9b079ddfdf055ced9619710c5a44aeb0b7e7172 ladder_text
hash vh1:24e0a4f0b40b2a230a996984bd153e0fe41b028ac73ba82e08917f5edc966178 ladder_rows
hash vh1:80045565848873d2f8ddf0507f6fb421798e3665913f0874f9001951e9aef5c1 ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:e44f3b007d0a3be3459f23f02f85e95abb7ee351138b370bc5d7ae2c8d196520 trivia_text
hash vh1:5565c8fb67ab25b7fcb80113eb6b3d5d73d0d4bd07983e49324a4fd95676bad1 attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
