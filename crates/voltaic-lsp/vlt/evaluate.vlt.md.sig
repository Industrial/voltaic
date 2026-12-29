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
hash vh1:9329594690fc84f67b7b4578a8873d85980a1fc913d46425838b648c2dea6132 LIMIT
hash vh1:b9f6a11a672cf1bae121dbbcacdd5743817ce765c3aa4708500fb81e1119f9ab PRIMITIVES
hash vh1:cc49497430d17c2568b1e39960d1298a4375389d962d7e4ba6b88b5fc17741a8 Candidate
hash vh1:d6aefd7bdc78271075eb545fb34179d16c336a3b65c461589a07251836b1893c Outcome
hash vh1:3712edf57a9181245cb03b1ae62358e847bad19c0274a3c8b29367abfe0a6b40 Outcome::label
hash vh1:950337fdc95dc2bb5ab1c153b5c918049371394d0fba7e2cb3691eca13ee33db Outcome::full
hash vh1:0dda5bdfb3eeee73c627bffa15d408e7ffb6e085f5bf8f3e81777ba53c3b1f6d cut
hash vh1:f2384e99551f43f0b6a0616079e36290efcda62c5d7d8b3ae2daba2d7ba0ae7f read_output
hash vh1:4ec40ed5b03521ef91cefc35c4e5f2edb67102010b9516fc86748d7d7c1f93c8 candidates
hash vh1:aa68e571fce91c555306dd575786a6cfaf09d7701d26b2d72affa134bff2d9b3 surface
hash vh1:48feeff66d86d890e60dbc028a7b8b6ecdedfebcc4f33d523ff5cce810513363 without_main
hash vh1:5513f564808a2a907a8423573f20f630fe271401e6248062a6ffdf8bfba818da lock_of
