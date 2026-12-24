# voltaic 2 signature sidecar — generated, do not edit
dotted_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + diverge @ path shared, text owned
separators : &[Token] -> &mut Vec<(usize, usize)> -> () ! diverge @ tokens shared, found shared
respelled : &str -> &[(usize, usize)] -> String @ text shared, found shared
line_of : &str -> usize -> usize @ text shared, at shared
DOTTED : Rewrite
