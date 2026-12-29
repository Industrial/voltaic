# voltaic interface 1.0 — generated, do not edit
edition 4.0
rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut depth + mut i + diverge @ _path shared, text owned
macro_argument : &[Token] -> Option<usize> ! none + mut at + diverge @ toks shared
interpolated_macro : &[StrPart] -> Option<usize> ! none + mut at + diverge @ parts shared
collect : &[Token] -> &mut Vec<(usize, usize, String)> -> () ! mut at + mut depth + mut i + diverge @ toks shared, edits shared
typed_parameters : &[Token] -> usize -> &mut Vec<(usize, usize, String)> -> () ! mut at + mut depth + mut i + diverge @ toks shared, from shared, edits shared
typed_tuple : &[Token] -> Option<usize> ! none + mut at + mut depth + mut i + diverge @ toks shared
type_end : &[Token] -> usize -> usize ! mut at + mut depth + mut i + diverge @ toks owned, from shared
after_group : &[Token] -> usize -> usize ! mut depth + mut i + diverge @ toks shared, at shared
applied : &str -> Vec<(usize, usize, String)> -> String @ text shared, edits shared
LAMBDA : Rewrite
hash vh1:d2533b0e75e6be135c6722ac0e7268c3f132c6079d2850baf5d89791b11bc30a LAMBDA
