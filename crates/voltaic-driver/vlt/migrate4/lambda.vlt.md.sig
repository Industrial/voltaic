# voltaic 2 signature sidecar — generated, do not edit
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
