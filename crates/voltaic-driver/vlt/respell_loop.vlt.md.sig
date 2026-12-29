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
hash vh1:6407f6d1363bc40c38e79b532d00eda944d485f932955ab5f1750c4fb8425cef catch_all
hash vh1:98037a1f95d8ad70df5b1128a893f90e85976b4581662f163034acc7401d9954 until_loop
hash vh1:4aacef9f6527c593f5be4b135b1eef3d676dd13a860ba3ddbc9877d03fbc3583 while_loop
hash vh1:0ab8bc0e189e7f2199437a78f0aed42d43944efcef8538a94bb16baac2d98cf7 for_loop
hash vh1:9015d993514dd89472835e67bfcb67049d6d026cdcc66f1c93332478989ebc5f if_row
hash vh1:dfa31091477d7c98aa86dba5b90316ffc6084ef5fea7caa69b74f0c18d3e06d3 indent_of
hash vh1:4953476bf0fd5b8309fc57b67b503a3f9907d9e09f60099375caeb237e9d8713 binds
hash vh1:08be8ca046005c34a8b475a120c74ce96e681573617f3aa044c39b33bd0d5a52 guard_statement
hash vh1:caaa0c5d55ed9c5278fb8d2d288304e87fa3741935b099ec644527a85e55c999 unpiped
