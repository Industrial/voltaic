# voltaic 2 signature sidecar — generated, do not edit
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
