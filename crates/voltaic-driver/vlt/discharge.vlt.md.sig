# voltaic interface 1.0 — generated, do not edit
edition 4.0
discharge : &mut Program -> &Declarations -> &Store -> &Outcome -> Vec<Unresolved> ! mut found @ program owned, declared owned, store owned, outcome owned
refusal : Span -> Code -> String -> Unresolved @ span owned, code owned, shown owned
STD_FAILS : &[&str]
CARRIER_METHODS : &[&str]
CHAIN_RESULT : &[&str]
CHAIN_OPTION : &[&str]
STD_ABSENT : &[&str]
typed_shapes : &Store -> &Outcome -> std::collections::BTreeMap<Span, u8> @ store shared, outcome shared
shape_of : &Ty -> u8 @ ty shared
methods_in : &Declarations -> Vec<(String, u8)> ! mut found @ declared shared
method_shape : &Plan -> &Expr -> Option<u8> ! none + diverge @ plan shared, e shared
known_with : &Program -> &Declarations -> Vec<(String, bool)> @ program shared, declared shared
methods_with : &Declarations -> Vec<(String, u8)> ! mut found @ declared shared
known_in : &Program -> Vec<(String, bool)> @ program shared
rows_of : &[(String, bool)] -> Vec<(String, Row)> @ known shared
note : &Plan -> Span -> Code -> String -> () @ plan shared, span owned, code owned, text owned
discharge_site : &mut Expr -> &Plan -> () ! mut ? + diverge @ e shared, plan shared
cheap : &Expr -> bool @ e shared
lower_else : &mut Expr -> &Plan -> () ! mut ? + diverge @ e shared, plan shared
propagate : &mut Program -> &Declarations -> Vec<Unresolved> ! mut ? + mut found + mut lift + diverge @ program shared, declared shared
walk_fns : &mut Program -> &Propagation -> () ! diverge @ program shared, plan shared
cover_tails : &FnDecl -> &Propagation -> () ! diverge @ f shared, plan shared
cover_tail_rows : &[Guard] -> &Propagation -> () ! diverge @ rows shared, plan shared
cover_tail_block : &Block -> &Propagation -> () ! diverge @ block shared, plan shared
cover_tail : &Expr -> &Propagation -> () ! diverge @ e shared, plan shared
opted_in : &Program -> bool @ program shared
unsigned_free : &Program -> bool @ program shared
unsigned_item : &Item -> bool @ __vlt_a0 shared
unarmed : &Program -> Program @ program shared
fn_shape : &FnDecl -> u8 @ f shared
clause_shape : &Clause -> u8 @ clause shared
built_shape : &Expr -> u8 @ e shared
written_shape : &TypeExpr -> u8 @ ty shared
slots_in : &Program -> Vec<(String, Vec<u8>)> @ program shared
slotted : &Propagation -> &Expr -> usize -> Vec<usize> @ plan shared, call shared, count shared
callee_name : &Expr -> Option<String> ! none @ e shared
propagate_site : &mut Expr -> &Propagation -> () ! mut ? + diverge @ e shared, plan shared
rewrite_site : &mut Expr -> &Propagation -> () ! mut ? @ e shared, plan shared
lift : &mut Expr -> &Propagation -> () ! mut ? @ operand shared, plan shared
note_not_admitted : &Propagation -> Span -> () @ plan shared, span owned
skips : &Expr -> Pass -> bool @ e owned, step shared
propagation_edits : &Program -> &Path -> Edits ! mut found + diverge @ program shared, from shared
surveyed : &Program -> &Path -> Propagation ! mut found + diverge @ program owned, from shared
FORMAT_MACROS : &[&str]
AMBIGUOUS_MESSAGE : &str
AMBIGUOUS_HELP : &str
ambiguous : &Program -> &Path -> &str -> Vec<Span> ! mut at + mut debugged + mut found + mut uses + diverge @ program shared, from shared, source shared
enclosing_end : &Program -> Span -> usize @ program shared, at shared
only_debugged : &str -> &str -> bool ! mut at + mut debugged + mut uses + diverge @ text shared, name shared
word_byte : u8 -> bool @ b shared
bare : &Expr -> &Expr ! diverge @ e owned
method_want : &Propagation -> &str -> u8 @ plan shared, name shared
cover_source : &Expr -> Pass -> () ! diverge @ e shared, step shared
is_arith : &BinaryOp -> bool @ op shared
reifies : &UnaryOp -> &Propagation -> bool @ op shared, plan shared
reads_field : &Propagation -> &str -> bool @ plan shared, name shared
fallible_here : &Expr -> &Propagation -> bool @ e shared, plan shared
path_want : &Propagation -> &str -> u8 @ plan shared, text shared
report_site : &Expr -> &Propagation -> () ! diverge @ e shared, plan shared
is_call_form : &Expr -> bool @ __vlt_a0 shared
Plan.known field
Plan.methods field
Plan.typed field
Plan.found field
Propagation.known field
Propagation.methods field
Propagation.slots field
Propagation.by_default field
Propagation.strict field
Propagation.lift field
Propagation.admits field
Propagation.report field
Propagation.seen field
Propagation.covered field
Propagation.tries field
Propagation.doubtful field
Propagation.bound field
Propagation.found field
Edits.marks field
Edits.drops field
hash vh1:5272541da86eb682b47185e2007db934370591e1965df2ce9e839e0d1f8561b0 Plan
hash vh1:c4b1e76db736972df9d1f69046a50efa7b0673d1cebbe29c4d01b1519e3d72ae discharge
hash vh1:cb078181524ab8a9e04e8fa2065f0a65bab939b32e6622a30f93c009cf585772 discharge_site
hash vh1:849b530c4e5b2a7d6ad6f4f8acd753e4271daf4aec045cf7f4fc2594063d1be8 Propagation
hash vh1:85ed32a4e5c90b8a1c55d07c6c9c8ff4205312a53bbac5ae0c84c3f4a39d0890 propagate
hash vh1:55b960e6718ff4acb126b0381372d4da6ad93a637f2df0355685979643a53a6c opted_in
hash vh1:1abc37d946eb0783a64363cf0f79d3b38ae9686cb8062e40ad4dba2704314494 unsigned_free
hash vh1:628ac24a6cc5b0b3d0eccae21946946dfd9775a88d199d1c5ed176a1fd37cef5 unarmed
hash vh1:b790cf2fc4dce3e26dc948866b6ad38072139c591201575a24269ce6a831c676 propagate_site
hash vh1:3dedfa15b53377317e4f44cc6b212f58eac717d0fd8934a8e071775721004904 skips
hash vh1:ab2998b13440e7cd856ffa2dfa95e2a68be23cfdca1ed6df3e9a898087bdecea Edits
hash vh1:fe0a50e0b60cd344b8dd8bc72b521b7067f571d6cec9de57bbf93c972e0edd99 propagation_edits
hash vh1:45cd43dbfc9cbf1aef14e10528d3f8de0cb3e2c64b25620d90842654eb6afd45 AMBIGUOUS_MESSAGE
hash vh1:4020dd5370b46e3284450a3f79aac552eb2550afd685155347b8d9eb97cc20cf AMBIGUOUS_HELP
hash vh1:d30d1c69bbc7f23115dbbe5b0b74ed2f4df96c3f95c5c8711b83982dcbcf72ca ambiguous
hash vh1:91f39c2ec6c3753ba3faa7721480ec0c8ea1f589e5ca5f2c239f1a239f0fe5e4 cover_source
