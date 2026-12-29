# voltaic interface 1.0 — generated, do not edit
edition 4.0
dotted_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + diverge @ path shared, text owned
separators : &[Token] -> bool -> &mut Vec<(usize, usize)> -> () ! mut at + diverge @ tokens shared, hole shared, found shared
glued_call : &[Token] -> usize -> Option<usize> ! none @ tokens shared, at shared
respelled : &str -> &[(usize, usize)] -> String @ text shared, found shared
line_of : &str -> usize -> usize @ text shared, at shared
DOTTED : Rewrite
hash vh1:7c0bcef66e1e48c3ed3716c1434a36f89b5edb7f9632b98bcdca7c8bcda8a798 DOTTED
