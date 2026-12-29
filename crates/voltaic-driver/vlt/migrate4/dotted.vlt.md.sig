# voltaic interface 1.0 — generated, do not edit
edition 4.0
dotted_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + diverge @ path shared, text owned
separators : &[Token] -> &mut Vec<(usize, usize)> -> () ! diverge @ tokens shared, found shared
respelled : &str -> &[(usize, usize)] -> String @ text shared, found shared
line_of : &str -> usize -> usize @ text shared, at shared
DOTTED : Rewrite
hash vh1:cf521615b850459c74726a322171b7d7cee5c45ac764dd621b2c5c09117aa97a DOTTED
