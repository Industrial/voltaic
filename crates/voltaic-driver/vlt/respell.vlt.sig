# voltaic 2 signature sidecar — generated, do not edit
respell : &str -> String @ source owned
spliced : &str -> &[(usize, usize, String)] -> String @ source shared, edits shared
names : &Token -> &str -> bool @ token shared, word shared
opens_statement : &[Token] -> usize -> bool @ tokens shared, i shared
ends_line : &Token -> bool @ token shared
line_end : &[Token] -> usize -> usize @ tokens shared, from shared
catch_all : &[Token] -> usize -> bool @ tokens shared, i shared
until_loop : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none @ source shared, tokens shared, i shared
binds : &Token -> bool @ token shared
guard_statement : &str -> &[Token] -> usize -> Option<(usize, usize, String)> ! none @ source shared, tokens shared, i shared
