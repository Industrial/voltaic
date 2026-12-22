# voltaic 2 signature sidecar — generated, do not edit
cache_dir : Option<PathBuf> ! none + io
refine : &Program -> &Solver -> &[Inferred] -> Vec<Unresolved> ! io + mut arity + mut found + mut fresh + mut last + mut queries @ program shared, solver shared, definitions shared
refine_in : &Program -> &Solver -> Option<PathBuf> -> (Vec<Unresolved>, Queries) ! io + mut arity + mut found + mut fresh + mut last + mut queries @ program owned, solver owned, cache owned
refine_planned : &Program -> &Solver -> &[Inferred] -> &[Ensured] -> (Vec<Unresolved>, Assertions) ! io + mut arity + mut found + mut fresh + mut last + mut queries @ program shared, solver shared, definitions shared, upstream shared
refine_with : &Program -> &Solver -> Option<PathBuf> -> Option<&[Inferred]> -> (Vec<Unresolved>, Queries) ! io + mut arity + mut found + mut fresh + mut last + mut queries @ program shared, solver shared, cache shared, definitions shared
known_ensures : &Program -> &[Ensured] -> Vec<Ensured> @ program shared, upstream shared
pure_functions : &Program -> &[Inferred] -> Vec<(String, usize)> @ program shared, definitions shared
names_a_function : &Program -> bool @ program shared
admits : &[(String, usize)] -> &Predicate -> bool @ pure shared, predicate shared
planned_with : &Program -> &Solver -> Option<PathBuf> -> Option<&[Inferred]> -> &[Ensured] -> (Vec<Unresolved>, Queries, Assertions) ! io + mut arity + mut found + mut fresh + mut last + mut queries @ program shared, solver shared, cache shared, definitions shared, upstream shared
guarded_functions : &Program -> &mut Vec<Unresolved> -> Vec<String> @ program shared, open shared
owner_at : &Item -> usize -> Option<&FnDecl> ! none @ __vlt_a0 shared, at shared
member_at : &[ClassMember] -> usize -> Option<&FnDecl> ! none @ members shared, at shared
remembered_verdict : &mut Session -> &str -> Option<&Path> -> &mut Queries -> Verdict ! io + mut queries @ session shared, body shared, cache shared, queries unique
record : &mut Expr -> &RefCell<Vec<Use>> -> () @ e shared, found shared
declared : &FnDecl -> &[(String, usize)] -> &mut Vec<Unresolved> -> Option<Refined> ! none + mut arity + mut found @ f shared, pure shared, open shared
width_of : &FnDecl -> &Predicate -> Result<Option<(u32, bool)>, &str> ! fail &str + mut found @ f shared, goal shared
narrowest : u32 -> u32 @ width owned
integer_width : &str -> Option<(u32, bool)> ! none @ text shared
constructed : &Checked -> Refined @ vouched shared
refused : &Problem -> Unresolved @ problem shared
outside : &str -> &str -> &str -> Span -> Unresolved @ function shared, subterm shared, rule shared, span owned
placeholder : usize -> String @ index shared
root_of : &str -> &str @ mention shared
reroot : &str -> &str -> String @ mention shared, to shared
placed : &Clause -> &Predicate -> Option<Predicate> ! none + mut found @ clause shared, predicate shared
unnamed : &[(String, usize)] -> &Predicate -> Option<(String, &'static str)> ! none @ pure shared, predicate shared
substituted : &Predicate -> &BTreeMap<String, Term> -> Predicate @ predicate shared, map owned
path_of : &Expr -> Option<String> ! none @ e shared
length_of : &Expr -> Option<i64> ! none @ e shared
unreferenced : &Expr -> &Expr @ e owned
argument : &str -> &Expr -> usize -> usize -> &[(String, usize)] -> Term @ mention shared, arg shared, index shared, fresh shared, pure shared
instantiated : Known -> &Predicate -> Vec<Predicate> @ it shared, wanted shared
checked : &Use -> &Refined -> &Known -> &mut Session -> usize -> Option<&Path> -> &mut Queries -> Option<Unresolved> ! none + io + mut last + mut queries @ one owned, refined owned, known shared, session shared, fresh shared, cache shared, queries shared
refuted_why : &[Predicate] -> &Predicate -> &mut Session -> Option<&Path> -> &mut Queries -> String ! io + mut queries @ held shared, wanted shared, session shared, cache shared, queries shared
bits_verdict : &[Predicate] -> &Predicate -> (u32, bool) -> &Solver -> Option<&Path> -> &mut Queries -> Verdict ! io + mut last + mut queries @ held owned, wanted owned, width owned, solver owned, cache owned, queries owned
bits_at : &[Predicate] -> &Predicate -> (u32, bool) -> &Solver -> Option<&Path> -> &mut Queries -> Verdict ! io + mut queries @ held shared, wanted shared, width shared, solver shared, cache owned, queries owned
as_bits : &Predicate -> Option<Predicate> ! none @ p shared
atom : &Term -> bool @ term shared
unchecked : &Use -> &Refined -> Unresolved @ one shared, refined shared
RULE_PARAMETER : &str
RULE_METHOD : &str
CACHE_VARIABLE : &str
RULE_WIDTH : &str
Use.name field
Use.span field
Use.args field
Use.at field
Refined.name field
Refined.arity field
Refined.goals field
Refined.written field
Refined.widths field
Refined.kinds field
Queries.asked field
Queries.remembered field
Known.held field
Known.pure field
Known.sizes field
Known.kinds field
Known.instantiated method
