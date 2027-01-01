# voltaic interface 1.0 — generated, do not edit
edition 4.0
cache_dir : Option<PathBuf> ! none + io
refine : &Program -> &Solver -> &[Inferred] -> Vec<Unresolved> ! io + mut arity + mut found + mut fresh + mut last + mut queries @ program shared, solver shared, definitions shared
refine_in : &Program -> &Solver -> Option<PathBuf> -> (Vec<Unresolved>, Queries) ! io + mut arity + mut found + mut fresh + mut last + mut queries @ program shared, solver owned, cache owned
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
checked : &Use -> &Refined -> &Known -> &mut Session -> usize -> Option<&Path> -> &mut Queries -> Option<Unresolved> ! none + io + mut last + mut queries @ one shared, refined shared, known shared, session shared, fresh shared, cache shared, queries shared
refuted_why : &[Predicate] -> &Predicate -> &mut Session -> Option<&Path> -> &mut Queries -> String ! io + mut queries @ held shared, wanted shared, session shared, cache shared, queries shared
bits_verdict : &[Predicate] -> &Predicate -> (u32, bool) -> &Solver -> Option<&Path> -> &mut Queries -> Verdict ! io + mut last + mut queries @ held shared, wanted shared, width shared, solver shared, cache shared, queries shared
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
hash vh1:27eb4a3756a23f614e72348a1eccf32f2d25d03961e22017773974ba9273361c Use
hash vh1:e204740ff5a5671aa4b58920e29a809f21cd5fe036a46b3f48f6647b079cd5d7 Refined
hash vh1:5324aa955394328c07339d17cfb053b4a998b6aaa078ddc3e7f5fc6011360d9d RULE_PARAMETER
hash vh1:7d7609682265886050e36908dd8b0f21549bba58783c1620f6244c8fdc7f07ea RULE_METHOD
hash vh1:a40742f6bc573ba50a3e8c64319471006866a9eb304b00b422a681b93055b592 CACHE_VARIABLE
hash vh1:ba727e5db54be30e0795badd7ae8768b7c08fa3c2bfd0e75ad67370a8807bdff Queries
hash vh1:c7e34f8420b1236d3e0218cf804d3d8d1697a5544a21de0b014e74fdc3bacab6 cache_dir
hash vh1:713e826fd67aed904376083e7f7167479527435468c1d0b0063236c13c8f6511 refine
hash vh1:f694aed972bb18cd1bacd48ddbd2b99a8783fe26a1ce1a353db619527f79d37e refine_in
hash vh1:eeb7f297493217606cd42a98577549736233989e9a5fcbeef6dd5a9e44a61eea refine_planned
hash vh1:5799225b4c65f5b3e8da72686a1156491d5db4c4390e28e07b5e89e3787549d4 admits
hash vh1:f3a310ea894b8d3e66da25900b1b35c2dd748ae04035188094cc16f8fe67330c remembered_verdict
hash vh1:8eb3d3eb436b6b9e0b3bda0e692f4ed03dbcc02bbdf954eed5b4834b5cc72c17 record
hash vh1:b1fd4be6088c43b69ddbf49386a33792c8ff04a1bcdea9744448d4989bf1961f RULE_WIDTH
hash vh1:e007851818cb2e7cda73748bddf93bcc87e8f290b52648255c466404e5f51172 placeholder
hash vh1:fd65628f55cd75d7bc26c96e8b7650f88044f7d02f1ff33e078f8e35573b193d reroot
hash vh1:485943fc70295e1dd21c3eb5a6f8ea5642bdd625671e6a1d2b6d7900b5844a39 unnamed
hash vh1:b55d55bd37d5346273dd2a52f1167f72fca7fb1c97eca9de00c8242b705e7d3b substituted
hash vh1:ceb5127832aeec5041534c1cdbc8dc141e47fa6cac66988cdf1bcd77904a9ca6 argument
hash vh1:5cc45fefce8569634f98616d5da0697640928e07b748c2a384553d90395af1c6 refuted_why
