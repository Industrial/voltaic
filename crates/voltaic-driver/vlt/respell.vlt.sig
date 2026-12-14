# voltaic 2 signature sidecar — generated, do not edit
respell : &str -> String ! mut at + mut chained + mut depth + mut dotted + mut eq + mut found + mut i + mut inside + mut j + mut k + mut limit + mut rounds + mut start + mut tested + mut text + mut typed + diverge @ source shared
attributes_respelled : &str -> String ! mut inside @ source shared
attribute_line : &str -> Option<String> ! none @ line shared
respelled_tokens : &str -> String ! mut at + mut chained + mut depth + mut dotted + mut eq + mut found + mut i + mut j + mut k + mut limit + mut start + mut tested + mut typed + diverge @ source shared
self_respelled : &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut at + mut typed + diverge @ tokens shared, i shared
hole_selves : &[StrPart] -> Vec<(usize, usize, String)> ! mut at + diverge @ parts shared
hole_tokens : &StrPart -> Option<&[Token]> ! none @ __vlt_a0 shared
spliced : &str -> &[(usize, usize, String)] -> String ! mut at @ source shared, edits shared
at_top_level : &str -> usize -> bool @ source shared, at shared
try_tail : &[Token] -> &str -> usize -> Option<(usize, usize, String)> ! none @ tokens shared, source shared, i shared
type_arguments : &[Token] -> &str -> usize -> Option<(usize, usize, String)> ! none + mut depth + mut j + diverge @ tokens shared, source shared, i shared
names : &Token -> &str -> bool @ token shared, word shared
opens_statement : &[Token] -> usize -> bool @ tokens shared, i shared
ends_line : &Token -> bool @ token shared
line_end : &[Token] -> usize -> usize ! mut j + diverge @ tokens shared, from shared
is_else_spelling : &[Token] -> usize -> bool @ tokens shared, i shared
else_edits : &[Token] -> usize -> Vec<(usize, usize, String)> ! mut eq + mut j + mut start + diverge @ tokens shared, i shared
catch_all : &[Token] -> usize -> bool @ tokens shared, i shared
until_loop : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut j + diverge @ source shared, tokens shared, i shared
while_loop : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut chained + mut depth + mut j + mut tested + diverge @ source shared, tokens shared, i shared
for_loop : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut at + mut depth + mut dotted + mut found + mut j + mut k + mut limit + diverge @ source shared, tokens shared, i shared
is_postfix_path : &[Token] -> usize -> usize -> bool ! mut dotted + mut j + diverge @ tokens shared, from shared, end shared
enclosing_fors : &str -> usize -> usize ! mut found + mut limit @ source shared, start shared
if_row : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut j + mut k + diverge @ source shared, tokens shared, i shared
opens_block : &[Token] -> usize -> bool ! mut k + diverge @ tokens shared, end shared
follows_a_ladder : &str -> usize -> &str -> bool @ source shared, start shared, pad shared
indent_of : &str -> usize -> &str @ source shared, start shared
binds : &Token -> bool @ token shared
guard_statement : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut depth + mut j + mut tested + diverge @ source shared, tokens shared, i shared
unpiped : &str -> String ! mut depth + mut i + mut j + mut rounds + mut text + diverge @ source shared
unpiped_once : &str -> Option<String> ! none + mut depth + mut i + mut j + diverge @ source shared
pipe_edit : &str -> &[Token] -> usize -> Option<String> ! none + mut depth + mut j + diverge @ source shared, tokens shared, i shared
takes_no_arguments : &Token -> bool @ token owned
chain_start : &[Token] -> usize -> usize ! mut depth + mut j + diverge @ tokens shared, i shared
stops_operand : &Token -> bool @ token shared
