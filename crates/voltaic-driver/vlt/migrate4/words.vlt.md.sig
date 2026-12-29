# voltaic interface 1.0 — generated, do not edit
edition 4.0
rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut depth + mut first + mut i + mut tested + diverge @ _path shared, text owned
line_at : &str -> usize -> usize @ text shared, at shared
named_word : &[Token] -> Option<usize> ! none + mut at + diverge @ toks shared
interpolated_word : &[StrPart] -> Option<usize> ! none + mut at + diverge @ parts shared
operates : Option<&Token> -> bool @ __vlt_a0 shared
collect : &[Token] -> &mut Vec<(usize, usize, String)> -> () ! mut at + mut depth + mut first + mut i + mut tested + diverge @ toks owned, edits shared
conjoins : &[Token] -> usize -> bool @ toks shared, at shared
negates : &[Token] -> usize -> bool @ toks shared, at shared
negation : &[Token] -> usize -> String @ toks shared, at shared
bracket_test : &[Token] -> usize -> &mut Vec<(usize, usize, String)> -> () ! mut depth + mut first + mut i + mut tested + diverge @ toks shared, at shared, edits shared
bounds_an_operand : &Token -> bool @ t shared
applied : &str -> Vec<(usize, usize, String)> -> String @ text shared, edits shared
WORDS : Rewrite
hash vh1:d3598a280cc1588c4eec4d016b60b14879b2b76a681d5d179bd5449ef78fc19c WORDS
