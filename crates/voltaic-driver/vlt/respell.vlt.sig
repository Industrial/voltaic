# voltaic 2 signature sidecar — generated, do not edit
respell : &str -> String ! mut at + mut chained + mut colon + mut depth + mut dotted + mut ds + mut end + mut eq + mut found + mut i + mut inside + mut j + mut k + mut limit + mut ls + mut rounds + mut start + mut t + mut tested + mut text + mut typed + diverge @ source shared
attributes_respelled : &str -> String ! mut inside @ source shared
attribute_line : &str -> Option<String> ! none @ line shared
respelled_tokens : &str -> String ! mut at + mut chained + mut colon + mut depth + mut dotted + mut ds + mut eq + mut found + mut i + mut j + mut k + mut limit + mut ls + mut start + mut t + mut tested + mut typed + diverge @ source shared
token_edits : &[Token] -> &str -> bool -> &mut Vec<(usize, usize, String)> -> () ! mut at + mut chained + mut colon + mut depth + mut dotted + mut ds + mut eq + mut found + mut i + mut j + mut k + mut limit + mut ls + mut start + mut t + mut tested + mut typed + diverge @ tokens shared, source shared, hole shared, edits shared
reads_in_place : &str -> &Token -> bool @ source shared, token shared
triple_of : &str -> &Token -> Option<(usize, usize)> ! none @ source shared, token shared
hole_edits : &[StrPart] -> &str -> Option<(usize, usize)> -> &mut Vec<(usize, usize, String)> -> () ! mut at + mut chained + mut colon + mut depth + mut dotted + mut ds + mut eq + mut found + mut i + mut j + mut k + mut limit + mut ls + mut start + mut t + mut tested + mut typed + diverge @ parts shared, source shared, triple shared, edits shared
placed_tokens : &[Token] -> &str -> Option<(usize, usize)> -> Vec<Token> ! mut ds + mut ls + mut t @ tokens shared, source shared, triple shared
triple_offset : &str -> usize -> usize -> usize -> usize ! mut ds + mut ls @ source shared, body_start shared, body_end shared, shown shared
closed : &[Token] -> Vec<Token> @ tokens shared
receivers_first : &str -> String ! mut at + mut depth + mut end + mut i + mut j + mut start + diverge @ source shared
fronted_signature : &[Token] -> &str -> usize -> Option<((usize, usize, String), (String, usize, usize))> ! none + mut depth + mut j + mut start + diverge @ tokens owned, source owned, i shared
fronted_equation : &[Token] -> &str -> usize -> &[(String, usize, usize)] -> Option<(usize, usize, String)> ! none + mut depth + mut end + mut j + mut start + diverge @ tokens owned, source owned, i shared, moved shared
fronted : &str -> &[Token] -> &[(usize, usize)] -> &str -> (usize, usize, String) @ source shared, tokens shared, parts shared, joint owned
squeezed : &str -> &[Token] -> (usize, usize) -> String @ source shared, tokens shared, part shared
is_self_type : &str -> bool @ text shared
is_self_pattern : &str -> bool @ text shared
split_at_depth : &[Token] -> usize -> usize -> bool -> Vec<(usize, usize)> ! mut depth + mut j + mut start + diverge @ tokens shared, from shared, end owned, arrows shared
self_respelled : &[Token] -> usize -> Option<(usize, usize, String)> ! none + mut at + mut typed + diverge @ tokens shared, i shared
hole_tokens : &StrPart -> Option<&[Token]> ! none @ __vlt_a0 shared
spliced : &str -> &[(usize, usize, String)] -> String ! mut at @ source shared, edits shared
at_top_level : &str -> usize -> bool @ source shared, at shared
try_tail : &[Token] -> &str -> usize -> Option<(usize, usize, String)> ! none @ tokens shared, source shared, i shared
type_arguments : &[Token] -> &str -> usize -> Option<(usize, usize, String)> ! none + mut colon + mut depth + mut j + mut start + diverge @ tokens shared, source shared, i shared
in_signature : &[Token] -> usize -> bool ! mut colon + mut j + mut start + diverge @ tokens shared, i shared
lowercase_name : &Token -> bool @ token shared
is_applied_to : &Token -> bool @ token shared
relowered : &str -> Vec<&str> ! mut i + mut inside + diverge @ source shared
relowered_among : &[Token] -> &str -> &mut Vec<&str> -> () ! mut i + diverge @ tokens shared, source shared, found shared
relowered_in_holes : &[StrPart] -> &str -> &mut Vec<&str> -> () ! mut i + diverge @ parts shared, source shared, found shared
verbatim_binder : &[Token] -> usize -> Option<usize> ! none + mut depth + mut j + diverge @ tokens shared, i shared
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
pipe_among : &str -> &[Token] -> Option<String> ! none + mut depth + mut i + mut j + diverge @ source shared, tokens shared
pipe_in_holes : &str -> &Token -> Option<String> ! none + mut depth + mut i + mut j + diverge @ source shared, token shared
pipe_edit : &str -> &[Token] -> usize -> Option<String> ! none + mut depth + mut j + diverge @ source shared, tokens shared, i shared
takes_no_arguments : &Token -> bool @ token owned
chain_start : &[Token] -> usize -> usize ! mut depth + mut j + diverge @ tokens shared, i shared
stops_operand : &Token -> bool @ token shared
