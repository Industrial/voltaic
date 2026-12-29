# voltaic 2 signature sidecar — generated, do not edit
dotted_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + diverge @ path shared, text owned
separators : &[Token] -> bool -> &mut Vec<(usize, usize)> -> () ! mut at + diverge @ tokens shared, hole shared, found shared
glued_call : &[Token] -> usize -> Option<usize> ! none @ tokens shared, at shared
respelled : &str -> &[(usize, usize)] -> String @ text shared, found shared
line_of : &str -> usize -> usize @ text shared, at shared
DOTTED : Rewrite
