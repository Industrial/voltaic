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
hash vh1:4ee4d0bee385d99e069076ae27287d67795d0e46014f93c6a58a5d13b82372ad stmt_text
hash vh1:8efb59693f36b9226bb7880db5c514006a19abdd3a4c5477b261a6ef71526fc9 stmts_text
hash vh1:98744837dd772d51608a0cc28cb1f7e49dc326f58e23e402bdc65adc5fa0dd5d binding_run_head
hash vh1:1beebe2069883de60dcf84419fa20362467f2ee2b7169bf23519ae9b529149e0 column_targets
hash vh1:fe40b8f3d157bc984651e3d8941815dd05a895fd8c59020dfc71755ff0eed0a4 stmt_parts
hash vh1:b703ad3f83212d0bbdb581757846e1bbf8b551102466cc62aa46e071ab0a8801 comment_text
hash vh1:00f317248aff4e2e7fc0730a41eb77080b26351615641c5dae33d71a8c99aaa3 aligned_text
hash vh1:1bd35c3b972ebc3d82003d25d7c42f07b28d41710df8dacb96b32bed38f79508 last_width
hash vh1:6f4b05b5a86bdaf9e11b9f60c4bba700f10df64553a3ae11539f60ef7ac381d6 binding_head
hash vh1:1fce041abd2bb9bf95f24caff80e814ac965a065a5759d5d19b085277ef7018f binding_text
hash vh1:a069a766d29f15777e98fde416bcc3ffc1ff032ce1d66fa36e765a172ec44b5c block_text
hash vh1:0190df5a5410a81b41a2019c7bddac634b20646718216a0b36205893b1e916a4 case_text
hash vh1:b78d7dd59cb92bcb286fee59ea536f2f1bafe366d6279fd8b1a42751b8636d60 on_its_row
hash vh1:5b329894e0d9efad483545d351aef701f75a46847393c260b771afcca6543bbe aligned_rows
hash vh1:c1fe241cc6e346b3c5ed8e07789ffe97d5a09163f80d9dd8bb09f672e1a18145 handler_text
hash vh1:e02fb353b587ff0a7584867036f82127b2028c198d18e37ff3209422e65523d8 code_text
hash vh1:c9167d646abe7821061cd735fcea50df69b6b2d1d2afeca41dabc9692b644dd5 condition_text
hash vh1:635a629ba00ec6e0cc079e4cd9692aa952f5a6654d0830fb0662a8ca90d3f082 ladder_text
hash vh1:bb4f75f54a33443cf5441eb937f5202898091887ac2e2763363943286298ec61 ladder_rows
hash vh1:e0b1e216d8914e012c93bc314381c7454cdc3bebb803260ab925390cb509fa9f ladder_arm
hash vh1:e2a866e5b1ae13cc62e3f65cea52f9595c0c72bdbcfeb502339f9c62e69bee33 chained_row
hash vh1:e14f25b5d47dbe890f75a1728fb02fb5ad2f13c4861b016703e6f9bac7d73c2e indent_text
hash vh1:c20d527050d33511cf50f75cebb509bb56a52edeb0a2b760ae2fffd977d9819b label_text
hash vh1:07bec520d8bcf4c975f9731da731ca2d217d78e04e3f484df4ed05b19460e883 trivia_text
hash vh1:92450e66211d7b4eb9e790fbe027b719a36ced2f500224fe0aeb5cc2a2b27446 attribute_line
hash vh1:4f85390d2d9143b51b78ea0b6565de40d3ddf4fa34cdd0dc60657dea41eb399a with_marker
