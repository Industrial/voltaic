# voltaic 2 signature sidecar — generated, do not edit
label : Outcome -> String @ it shared
full : Outcome -> String @ it shared
cut : &str -> String @ text shared
read_output : &str -> Outcome @ text shared
candidates : &str -> &str -> Vec<Candidate> ! none + mut dotted + mut escaped + mut foreign + mut i + mut offset + diverge @ source owned, lock shared
inner : &Program -> &Query -> &[Token] -> &str -> &[(String, Span)] -> &str -> &str -> Vec<Candidate> ! none + mut dotted + diverge @ program shared, query shared, toks shared, source owned, defined shared, ambient shared, lock shared
hoistable : &Stmt -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option<(String, Span, String)> ! none + mut dotted + diverge @ stmt shared, query shared, toks shared, source shared, defined shared
surface : &Ty -> Option<String> ! none + mut dotted + diverge @ ty shared
argument : &str -> String @ text shared
names_any : &[Token] -> Span -> &[String] -> bool ! mut dotted @ toks shared, span shared, names shared
line_end : &str -> usize -> usize @ source shared, from shared
bound : &Item -> &Query -> Option<(String, Span, bool)> ! none @ item shared, query owned
judged : &FnDecl -> &Query -> Option<(String, Span, bool)> ! none @ decl shared, query shared
named_of : &Item -> Option<String> ! none @ item shared
named : &Program -> Vec<(String, Span)> @ program shared
surrounding : &Program -> &[Token] -> &str -> (String, bool) ! none + mut escaped @ program shared, toks shared, source shared
imported : &Program -> Vec<String> @ program shared
imports_its_crate : &Item -> bool @ __vlt_a0 shared
not_word : char -> bool @ c shared
inside : Span -> &Token -> bool @ span shared, tok shared
word_of : &Token -> Option<String> ! none @ tok shared
mentioned : &[Token] -> Span -> Vec<String> ! none @ toks shared, span shared
escapes : &[Token] -> Span -> bool @ toks shared, span shared
escaping : &Token -> bool @ tok shared
reaches_out : &[Token] -> Span -> &[String] -> bool ! mut i + diverge @ toks shared, span shared, foreign shared
closure : &[(String, Span)] -> &[Token] -> Span -> Vec<Span> ! none + diverge @ defined shared, toks shared, start shared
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
