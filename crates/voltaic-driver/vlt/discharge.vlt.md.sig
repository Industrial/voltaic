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
async_names : &Program -> Vec<String> @ program shared
rows_of : &[(String, bool)] -> Vec<(String, Row)> @ known shared
note : &Plan -> Span -> Code -> String -> () @ plan shared, span owned, code owned, text owned
discharge_site : &mut Expr -> &Plan -> () ! mut ? + diverge @ e shared, plan shared
cheap : &Expr -> bool @ e shared
lower_else : &mut Expr -> &Plan -> () ! mut ? + diverge @ e shared, plan shared
propagate : &mut Program -> &Declarations -> Vec<Unresolved> ! mut ? + mut found + mut lift + diverge @ program shared, declared shared
walk_fns : &mut Program -> &Propagation -> () ! diverge @ program shared, plan shared
cover_tails : &FnDecl -> &Propagation -> () ! diverge @ f shared, plan shared
cover_local_tails : &[Stmt] -> &Propagation -> () ! diverge @ stmts shared, plan shared
cover_tail_rows : &[Guard] -> &Propagation -> () ! diverge @ rows shared, plan shared
cover_tail_block : &Block -> &Propagation -> () ! diverge @ block shared, plan shared
cover_returned_binding : &[Stmt] -> &Propagation -> () ! diverge @ stmts shared, plan shared
cover_tail : &Expr -> &Propagation -> () ! diverge @ e shared, plan shared
opted_in : &Program -> bool @ program owned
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
hash vh1:624f15a1460b8162b238c049f4b0373c4ac4119169b3de6f20d757ae58f744d4 discharge
hash vh1:1a8f2bb9d085acd806f3036bb44710d72ce4e51ac168e0f392b03501650cfc1b discharge_site
hash vh1:849b530c4e5b2a7d6ad6f4f8acd753e4271daf4aec045cf7f4fc2594063d1be8 Propagation
hash vh1:70f733241508b9be6b689d55b5b10ac540100f5de3b0388068a4a26ed7135c4a propagate
hash vh1:6a41fe69b92dac5560cd0fb52aca95f47bfe6dfe4a541033fa6702df90afe968 opted_in
hash vh1:1abc37d946eb0783a64363cf0f79d3b38ae9686cb8062e40ad4dba2704314494 unsigned_free
hash vh1:c9342c30852dd02b37ff1210a072163c346373bbda6616130a91744f9cd45019 unarmed
hash vh1:c8724e663c52c9ee650c153421a59adb6e90cd3bbf86577253e210c7dd6cd854 propagate_site
hash vh1:158513d727e6b5d68631b0288002bfaba922c915aa31b978ade346dce62f7b7d skips
hash vh1:ab2998b13440e7cd856ffa2dfa95e2a68be23cfdca1ed6df3e9a898087bdecea Edits
hash vh1:02403ea0c19d386ad8e7fb0353f362719c9b343545c792aaaf9c45c5a9ceaf85 propagation_edits
hash vh1:45cd43dbfc9cbf1aef14e10528d3f8de0cb3e2c64b25620d90842654eb6afd45 AMBIGUOUS_MESSAGE
hash vh1:4020dd5370b46e3284450a3f79aac552eb2550afd685155347b8d9eb97cc20cf AMBIGUOUS_HELP
hash vh1:8b23fa0fb7444af240d703cfe3e5880ba61239b8af67471e41cbcbf25ce2a482 ambiguous
hash vh1:34f5a2914f77fcfd49ac90547809427a8ae0e87692f9af601734e779e9f0a3c8 cover_source
