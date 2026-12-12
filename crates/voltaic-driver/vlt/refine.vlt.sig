# voltaic 2 signature sidecar — generated, do not edit
cache_dir : Option<PathBuf> ! none + io
refine : &Program -> &Solver -> Vec<Unresolved> ! none + io + mut arity + mut found + mut fresh + mut held + mut out + mut queries @ program shared, solver shared
refine_in : &Program -> &Solver -> Option<PathBuf> -> (Vec<Unresolved>, Queries) ! io + mut arity + mut found + mut fresh + mut held + mut out + mut queries @ program shared, solver shared, cache shared
remembered_verdict : &mut Session -> &[Predicate] -> &Predicate -> Option<&Path> -> &mut Queries -> Verdict ! io + mut queries @ session shared, held shared, goal shared, cache shared, queries unique
record : &mut Expr -> &RefCell<Vec<Use>> -> () @ e shared, found shared
declared : &FnDecl -> &mut Vec<Unresolved> -> Option<Refined> ! none + mut arity + mut found + mut out @ f shared, open shared
outside : &str -> &str -> &str -> Span -> Unresolved @ function shared, subterm shared, rule shared, span owned
placeholder : usize -> String @ index shared
root_of : &str -> &str @ mention shared
reroot : &str -> &str -> String @ mention shared, to shared
placed : &Clause -> &Predicate -> Option<Predicate> ! none + mut found + mut out @ clause shared, predicate shared
substituted : &Predicate -> &BTreeMap<String, Term> -> Predicate ! mut out @ predicate shared, map owned
rewritten : &Term -> &BTreeMap<String, Term> -> Term ! mut out @ term shared, map shared
path_of : &Expr -> Option<String> ! none @ e shared
length_of : &Expr -> Option<i64> ! none @ e shared
argument : &str -> &Expr -> usize -> usize -> Term @ mention shared, arg shared, index shared, fresh shared
checked : &Use -> &Refined -> Option<&FnDecl> -> &mut Session -> usize -> Option<&Path> -> &mut Queries -> Option<Unresolved> ! none + io + mut held + mut out + mut queries @ one owned, refined owned, owner shared, session shared, fresh shared, cache shared, queries shared
unchecked : &Use -> &Refined -> Unresolved @ one shared, refined shared
RULE_PARAMETER : &str
RULE_METHOD : &str
CACHE_VARIABLE : &str
Use.name field
Use.span field
Use.args field
Use.at field
Refined.name field
Refined.arity field
Refined.goals field
Refined.written field
Queries.asked field
Queries.remembered field
