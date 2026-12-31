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
hash vh1:7521377667ba995854af9bcabd8530a4c9f7169cd8fbd92e1e9351f1d501e7f2 stmt_text
hash vh1:0693ff743a38196a4d72aa8124b37cc2022a5776a8a4bcb85c45cd2dbdd8a76a stmts_text
hash vh1:ce2bab5f39aa7e5b4c5b54e7fd0a226da509f87a6040727f9d9ca2242f5dec4a binding_run_head
hash vh1:1beebe2069883de60dcf84419fa20362467f2ee2b7169bf23519ae9b529149e0 column_targets
hash vh1:6c6fcafd026d3a6cda2a24cd23ec378a109ff89b3b29c5f72926d28f5ea1607b stmt_parts
hash vh1:408bfcde75988c2f482bbaceb2279c31d6f796921486fd9b8a74a1ffa8c799b7 comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:491d768ddfe3d234b710d5050474ed89fc26000c32406e51e9880473f9549aba binding_head
hash vh1:e0b1205f87d19e1932d8bd4b31ea455b3732dfeb3ff6cdc598dc1889941e89db binding_text
hash vh1:8f48a53c7799ff61e3d18cb10691b4fff66b020484e477b2ad4701edbf519cde block_text
hash vh1:4526e8f6d8b1b93083e20083d9d87aa4661c9a2c0bb20f775ca8371544cf0a36 case_text
hash vh1:21fc4086f5ddca679c02dc03aac21c7bd0ea4d5d5e410bc4feef4e15c2bef51f on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:a34564c2c9210bfdc71f4b48c87aa9f8c85ca9d38e3d3b332d976292b239eead handler_text
hash vh1:09a562e5a5d90eec539edaedc296e6f16cab103984bccdcb1bc3ca5d8a9b9d7b code_text
hash vh1:3c2e60a4020a83de16f06e931f1bfbd4b104fd6db0dbe9a1c0c07a149e40a68c condition_text
hash vh1:ebd7660bbf74d5ba7ba4938cc644b7e1d05b477ae506b78253789809b2f4ca42 ladder_text
hash vh1:4e0de8e50b7ee3045486084f8776d9d438bd488641a6435f958ff256d5e45982 ladder_rows
hash vh1:2719ff3d85c6aaf104892a411ad16bf7e504c3cae4538a636fe5ecb5606192d4 ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:e44f3b007d0a3be3459f23f02f85e95abb7ee351138b370bc5d7ae2c8d196520 trivia_text
hash vh1:5565c8fb67ab25b7fcb80113eb6b3d5d73d0d4bd07983e49324a4fd95676bad1 attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
