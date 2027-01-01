# voltaic interface 1.0 — generated, do not edit
edition 4.0
dotted_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + diverge @ path owned, text owned
separators : &[Token] -> bool -> &mut Vec<(usize, usize)> -> () ! mut at + diverge @ tokens shared, hole shared, found shared
glued_call : &[Token] -> usize -> Option<usize> ! none @ tokens shared, at shared
respelled : &str -> &[(usize, usize)] -> String @ text shared, found shared
line_of : &str -> usize -> usize @ text shared, at shared
unbuilt_note : &Path -> &str -> Vec<Refusal> @ path shared, text shared
DOTTED : Rewrite
hash vh1:acf1771115df613081ac9d39d81851433c740bdf683fecb94f17993846514d74 DOTTED
