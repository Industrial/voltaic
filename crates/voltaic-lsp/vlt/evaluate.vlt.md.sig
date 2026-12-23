# voltaic 2 signature sidecar — generated, do not edit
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
