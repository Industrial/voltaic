# voltaic interface 1.0 — generated, do not edit
edition 4.0
respell : &str -> String ! mut at + mut colon + mut depth + mut ds + mut end + mut eq + mut i + mut inside + mut j + mut ls + mut start + mut t + mut typed + diverge @ source shared
attributes_respelled : &str -> String ! mut inside @ source shared
attribute_line : &str -> Option<String> ! none @ line shared
respelled_tokens : &str -> String ! mut at + mut colon + mut depth + mut ds + mut eq + mut i + mut j + mut ls + mut start + mut t + mut typed + diverge @ source shared
token_edits : &[Token] -> &str -> bool -> &mut Vec<(usize, usize, String)> -> () ! mut at + mut colon + mut depth + mut ds + mut eq + mut i + mut j + mut ls + mut start + mut t + mut typed + diverge @ tokens shared, source shared, hole shared, edits shared
reads_in_place : &str -> &Token -> bool @ source shared, token shared
triple_of : &str -> &Token -> Option<(usize, usize)> ! none @ source shared, token shared
hole_edits : &[StrPart] -> &str -> Option<(usize, usize)> -> &mut Vec<(usize, usize, String)> -> () ! mut at + mut colon + mut depth + mut ds + mut eq + mut i + mut j + mut ls + mut start + mut t + mut typed + diverge @ parts shared, source shared, triple shared, edits shared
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
hash vh1:8957163f623e3622dead6a2605fb3542fa2f7106882df15810ac5e37918c846a respell
hash vh1:96cc57b9ec942a47844331f873a32069f6f2982d12e2cc53c533019d198f085d reads_in_place
hash vh1:62e1178c6968b1dd3f8fed5e3afb2a14b6c11e397a70fe1944b085268420f7af closed
hash vh1:2a521f93217935ef321e9720ba1ddfbd60a0ac83b2f21bb241b7c3c00e2d5a0f hole_tokens
hash vh1:304dc7b9b0f324492f8bba42a85d4c9c28448d84379fa3d526099da42eec3630 relowered
hash vh1:071d26c2d0bcf1d5dbaaa80ac5071338d187f223bc5a57079f677354620204e2 names
hash vh1:b9c3bff3cef55393383878c00ff5299ed5e72571d7402f80080258739e35ff5b opens_statement
hash vh1:2eb12e70516ae6ec5646cc1ed7858b02cf0e8e70bdac2499c26a084ef2b85ec6 ends_line
hash vh1:9e6b0138c2c00273d9bc9044300bd0a0bdbda6e3b9e5267e79661f1b5ece290c line_end
