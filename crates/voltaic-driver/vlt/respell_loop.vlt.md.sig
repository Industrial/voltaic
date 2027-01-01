# voltaic interface 1.0 — generated, do not edit
edition 4.0
catch_all : &[Token] -> usize -> bool @ tokens shared, i shared
until_loop : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none @ source shared, tokens shared, i shared
while_loop : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut chained + mut depth + mut j + mut tested + diverge @ source shared, tokens shared, i shared
for_loop : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut at + mut depth + mut dotted + mut found + mut j + mut k + mut limit + diverge @ source shared, tokens shared, i shared
is_postfix_path : &[Token] -> usize -> usize -> bool ! mut dotted + mut j + diverge @ tokens shared, from shared, end shared
enclosing_fors : &str -> usize -> usize ! mut found + mut limit @ source shared, start shared
if_row : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut k + diverge @ source shared, tokens shared, i shared
opens_block : &[Token] -> usize -> bool ! mut k + diverge @ tokens shared, end shared
follows_a_ladder : &str -> usize -> &str -> bool @ source shared, start shared, pad shared
indent_of : &str -> usize -> &str @ source shared, start shared
binds : &Token -> bool @ token shared
guard_statement : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut depth + mut j + mut tested + diverge @ source shared, tokens shared, i shared
unpiped : &str -> String ! mut depth + mut i + mut j + mut rounds + mut text + diverge @ source shared
unpiped_once : &str -> Option<String> ! none + mut depth + mut i + mut j + diverge @ source shared
pipe_among : &str -> &[Token] -> Option<String> ! none + mut depth + mut i + mut j + diverge @ source shared, tokens shared
pipe_in_holes : &str -> &Token -> Option<String> ! none + mut depth + mut i + mut j + diverge @ source shared, token shared
pipe_edit : &str -> &[Token] -> usize -> Option<String> ! none + mut depth + mut j + diverge @ source shared, tokens shared, i shared
takes_no_arguments : &Token -> bool @ token owned
chain_start : &[Token] -> usize -> usize ! mut depth + mut j + diverge @ tokens shared, i shared
stops_operand : &Token -> bool @ token shared
hash vh1:af7fea757459705a93de854f608bfd6201ea973704e753f422001cf5594eaf4f catch_all
hash vh1:447e85d35525c2df6cb3e80ff35deed5bf820e22847ddc5db4dc8c8e1550ce35 until_loop
hash vh1:f8e3f2f89ca8ba56b64616de66768febedbafaf6e590eb39598df1f3043d690c while_loop
hash vh1:daf71088154efcd78bcacfcc6d0b66bcbda471bc51f87c961511a35d76b01ef0 for_loop
hash vh1:f78c0ec40de91a274fe0fcd8086a5aefed7b6593e2c37135a889289f6d632074 if_row
hash vh1:dfa31091477d7c98aa86dba5b90316ffc6084ef5fea7caa69b74f0c18d3e06d3 indent_of
hash vh1:4953476bf0fd5b8309fc57b67b503a3f9907d9e09f60099375caeb237e9d8713 binds
hash vh1:07e76318e86eb8f58398484e3a259b844caaa8bec4edb79d83d9254c05f4c5ad guard_statement
hash vh1:c415b787c746151640b4e012eef33b1ad113e80357b3eca85aa8e50f2008c564 unpiped
