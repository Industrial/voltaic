# voltaic 2 signature sidecar — generated, do not edit
cache_dir : Option<PathBuf> ! none + io
refine : &Program -> &Solver -> Vec<Unresolved> ! none + io @ program shared, solver shared
refine_in : &Program -> &Solver -> Option<PathBuf> -> (Vec<Unresolved>, Queries) @ program shared, solver shared, cache shared
remembered_verdict : &Solver -> &[Predicate] -> &Predicate -> Option<&Path> -> &mut Queries -> Verdict ! mut queries @ solver shared, held shared, goal shared, cache shared, queries unique
record : &mut Expr -> &RefCell<Vec<Use>> -> () @ e shared, found shared
declared : &FnDecl -> &mut Vec<Unresolved> -> Option<Refined> ! none @ f shared, open shared
outside : &str -> &str -> &str -> Span -> Unresolved @ function shared, subterm shared, rule shared, span owned
placeholder : usize -> String @ index shared
root_of : &str -> &str @ mention shared
reroot : &str -> &str -> String @ mention shared, to shared
placed : &Clause -> &Predicate -> Option<Predicate> ! none @ clause shared, predicate owned
substituted : &Predicate -> &BTreeMap<String, Term> -> Predicate @ predicate shared, map owned
rewritten : &Term -> &BTreeMap<String, Term> -> Term @ term shared, map shared
path_of : &Expr -> Option<String> ! none @ e shared
length_of : &Expr -> Option<i64> ! none @ e shared
argument : &str -> &Expr -> usize -> usize -> Term @ mention shared, arg shared, index shared, fresh shared
checked : &Use -> &Refined -> Option<&FnDecl> -> &Solver -> usize -> Option<&Path> -> &mut Queries -> Option<Unresolved> ! none + mut held @ one owned, refined owned, owner shared, solver shared, fresh shared, cache shared, queries shared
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
