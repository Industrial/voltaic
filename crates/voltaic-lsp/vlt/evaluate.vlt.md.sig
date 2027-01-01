# voltaic interface 1.0 — generated, do not edit
edition 4.0
label : Outcome -> String @ it shared
full : Outcome -> String @ it shared
cut : &str -> String @ text shared
read_output : &str -> Outcome @ text shared
candidates : &str -> &str -> Vec<Candidate> ! mut dotted + mut escaped + mut foreign + mut i + mut offset + mut peeled + mut ty + diverge @ source owned, lock shared
inner : &Program -> &Query -> &[Token] -> &str -> &[(String, Span)] -> &str -> &str -> Vec<Candidate> ! mut dotted + mut peeled + mut ty + diverge @ program shared, query shared, toks owned, source owned, defined owned, ambient owned, lock owned
parts_of : &Clause -> Vec<&Expr> ! mut dotted + mut peeled + mut ty + diverge @ clause shared
tail_into : &Block -> &mut Vec<&Expr> -> () @ block shared, found shared
parts_into : &Expr -> &mut Vec<&Expr> -> () ! mut dotted + mut peeled + mut ty + diverge @ e shared, found shared
arguments_into : &[Expr] -> &mut Vec<&Expr> -> () ! mut dotted + mut peeled + mut ty + diverge @ args shared, found shared
unwrapped : &Expr -> &Expr ! mut dotted + mut peeled + mut ty + diverge @ e owned
part_hoist : &Expr -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option<(String, Span, String)> ! none + mut dotted + mut peeled + mut ty + diverge @ e shared, query owned, toks owned, source owned, defined owned
tail_of : &Clause -> Option<&Ty> -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option<((String, Span, String), Span)> ! none + mut dotted + mut peeled + mut ty + diverge @ clause shared, returned shared, query shared, toks shared, source shared, defined shared
candidate : (String, Span, String) -> Span -> &[Token] -> &str -> &[(String, Span)] -> &str -> &str -> Candidate ! diverge @ lifted shared, item owned, toks shared, source owned, defined shared, ambient shared, lock shared
clause_blocks : &Clause -> Vec<&Block> @ clause shared
statements : Vec<&Block> -> Vec<&Stmt> ! diverge @ blocks shared
opaque : &Expr -> bool @ e shared
returned_type : &FnDecl -> &Query -> Option<Ty> ! none + mut peeled + mut ty + diverge @ decl shared, query shared
hoistable : &Stmt -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option<(String, Span, String)> ! none + mut dotted + mut peeled + mut ty + diverge @ stmt shared, query owned, toks owned, source owned, defined owned
hoist : usize -> Span -> &Ty -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option<(String, Span, String)> ! none + mut dotted + mut peeled + mut ty + diverge @ start owned, rhs owned, ty owned, query owned, toks owned, source owned, defined owned
hoist_as : (String, usize) -> Span -> &Ty -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option<(String, Span, String)> ! none + mut dotted + mut peeled + mut ty + diverge @ named shared, rhs owned, ty shared, query shared, toks shared, source shared, defined shared
reindented : &str -> usize -> usize -> &str -> String @ source shared, start shared, from shared, text shared
column : &str -> usize -> usize @ source shared, at shared
surface : &Ty -> Option<String> ! none + mut dotted + mut peeled + mut ty + diverge @ ty shared
argument : &str -> String @ text shared
names_any : &[Token] -> Span -> &[String] -> bool ! mut dotted @ toks shared, span shared, names shared
line_end : &str -> usize -> usize @ source shared, from shared
bound : &Item -> &Query -> Option<(String, Span, bool)> ! none @ item shared, query owned
judged : &FnDecl -> &Query -> Option<(String, Span, bool)> ! none @ decl shared, query shared
named_of : &Item -> Option<String> ! none @ item shared
named : &Program -> Vec<(String, Span)> @ program shared
surrounding : &Program -> &[Token] -> &str -> (String, bool) ! mut escaped @ program shared, toks shared, source shared
imported : &Program -> Vec<String> @ program shared
imports_its_crate : &Item -> bool @ __vlt_a0 shared
not_word : char -> bool @ c shared
inside : Span -> &Token -> bool @ span shared, tok shared
word_of : &Token -> Option<String> ! none @ tok shared
mentioned : &[Token] -> Span -> Vec<String> @ toks shared, span shared
escapes : &[Token] -> Span -> bool @ toks shared, span shared
escaping : &Token -> bool @ tok shared
reaches_out : &[Token] -> Span -> &[String] -> bool ! mut i + diverge @ toks shared, span shared, foreign shared
closure : &[(String, Span)] -> &[Token] -> Span -> Vec<Span> ! diverge @ defined shared, toks shared, start shared
equation_end : &str -> &str -> Span -> usize ! mut i + mut offset + diverge @ source shared, name shared, span shared
without_main : &str -> String @ source shared
lock_of : &Path -> String ! io @ document shared
LIMIT : usize
PRIMITIVES : &[&str]
Candidate.name field
Candidate.item field
Candidate.at field
Candidate.key field
Candidate.auto field
Candidate.hoisted field
Outcome.0 field
Outcome.1 field
Outcome.label method
Outcome.full method
Outcome.Shown variant 2
Outcome.Typed variant 1
Outcome.Failed variant 1
Outcome.TimedOut variant 0
hash vh1:f45e6e2ec83606e3fb532239b79da088731c50843f28d157395403ba1d18d0b8 LIMIT
hash vh1:2b1e040b8befe5a2f1c0c8f3eb6ba62fb3d89656832e37bcd775afa93e404f77 PRIMITIVES
hash vh1:cc49497430d17c2568b1e39960d1298a4375389d962d7e4ba6b88b5fc17741a8 Candidate
hash vh1:d6aefd7bdc78271075eb545fb34179d16c336a3b65c461589a07251836b1893c Outcome
hash vh1:81fc887152b4b13bdaac3a6f7128bf4e088541035775f4db25adf09d662aec08 Outcome::label
hash vh1:6c25ec5d7e144dad52ec34174b5c7ba01e87930553152d19513d95134d79f7e9 Outcome::full
hash vh1:ebcb2e9bfa0af958bd706d868391c79c5e33c9b6efecdc3475f51ba3d963d4ba cut
hash vh1:a58715ebec15c82207b9f7848dd77d191b9aa4a29d0a2fa96ec7ffd87e86d3be read_output
hash vh1:ff73bce28523f8731212a281d3d115536e1fd2442070c65a7618bdd903dce5fa candidates
hash vh1:e17e3ab3ef72336c9cfea7b2a830527fa4205e025d1ca02edb45e6df8067ddff surface
hash vh1:1ec24be33d59260d82a382d1833cc6848ef07a05de84f1e97f410220c50a5dbc without_main
hash vh1:b09d44779cd3ff1eab3bbd4b927eeb6c0975be1f5b5f9d4a8fd4e880222a82c9 lock_of
