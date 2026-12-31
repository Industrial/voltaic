# voltaic interface 1.0 — generated, do not edit
edition 4.0
mode_of : &str -> &[voltaic_ast::Clause] -> Mode ! mut found + mut index + diverge @ name owned, clauses owned
mode_with : &str -> &[voltaic_ast::Clause] -> bool -> Mode ! mut found + mut index + diverge @ name shared, clauses shared, unit shared
binder_of : &str -> &str @ name shared
reached_on : &[voltaic_ast::Clause] -> Vec<(String, Vec<String>, voltaic_ast::Span)> ! diverge @ clauses shared
collect_calls_block : &Block -> &mut Vec<(String, Vec<String>, voltaic_ast::Span)> -> () ! diverge @ block shared, found shared
collect_calls : &Expr -> &mut Vec<(String, Vec<String>, voltaic_ast::Span)> -> () ! diverge @ e shared, found shared
demands_of : &[voltaic_ast::Clause] -> Vec<Demand> ! mut index + diverge @ clauses owned
demands_with : &[voltaic_ast::Clause] -> bool -> Vec<Demand> ! mut index + diverge @ clauses shared, unit shared
demands_in : &Expr -> Vec<Demand> ! mut index + diverge @ e shared
walk_block : &Block -> &mut Vec<Demand> -> bool -> () ! mut index + diverge @ block shared, found shared, escaping shared
walk_expr : &Expr -> &mut Vec<Demand> -> bool -> () ! mut index + diverge @ e shared, found shared, escaping shared
mutations_of : &[voltaic_ast::Clause] -> Vec<Mutation> ! mut at + diverge @ clauses shared
mutations_in : &Expr -> Vec<Mutation> ! mut at + diverge @ e shared
mutated_block : &Block -> &mut Vec<Mutation> -> () ! mut at + diverge @ block shared, found shared
mutated_condition : &voltaic_ast::Condition -> &mut Vec<Mutation> -> () ! mut at + diverge @ condition shared, found shared
mutated_all : &[Expr] -> &mut Vec<Mutation> -> () ! mut at + diverge @ items shared, found shared
mutated : &Expr -> &mut Vec<Mutation> -> () ! mut at + diverge @ e shared, found shared
note_place : &Expr -> &mut Vec<Mutation> -> () ! diverge @ target shared, found shared
note_lent : &Expr -> &mut Vec<Mutation> -> () @ value shared, found shared
ref_mut_in : &Pattern -> bool ! diverge @ p shared
note_call : &Expr -> &str -> &mut Vec<Mutation> -> () @ recv shared, method shared, found shared
note_named : &str -> voltaic_ast::Span -> &mut Vec<Mutation> -> () ! mut at + diverge @ code shared, span owned, found shared
may_need_mut : &[char] -> usize -> usize -> bool ! mut at + diverge @ chars owned, start shared, end owned
member_may_need_mut : &[char] -> usize -> bool ! mut at + diverge @ chars shared, end shared
not_word : char -> bool @ c shared
root_ident : &Expr -> Option<&voltaic_ast::Ident> ! none @ __vlt_a0 shared
returns_unit : &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> &[(String, Ty)] -> bool @ sig shared, clauses shared, globals shared
unit_clause : &voltaic_ast::Clause -> &[(String, Ty)] -> bool ! mut at + mut left + diverge @ clause shared, globals owned
unit_last : &Block -> &[(String, Ty)] -> bool ! mut at + mut left + diverge @ block shared, globals owned
unit_expr : &Expr -> &[(String, Ty)] -> bool ! mut at + mut left + diverge @ e shared, globals owned
ends_in_unit : &Ty -> usize -> bool ! mut at + mut left + diverge @ t shared, arity shared
is_method_ref : &Expr -> bool @ __vlt_a0 shared
root_name : &Expr -> Option<String> ! none @ __vlt_a0 shared
root_path : &Expr -> Option<Vec<String>> ! none @ __vlt_a0 shared
INDEXED : &str
Demand.name field
Demand.mode field
Demand.span field
Touch.0 field
Mutation.name field
Mutation.at field
Mutation.place field
Mutation.touch field
Touch.Rebinds variant 0
Touch.Through variant 0
Touch.Calls variant 1
Touch.Named variant 0
hash vh1:da4ba97eb406200d2a1e2ccfafbb96e760dc63193e25062af469227c670f5ad9 Demand
hash vh1:2b3f46070171a7006d18797512eca2a7a749f8df2fe291084ce6682b3aba20d2 mode_of
hash vh1:2873a5936242debc88069bc35a6c1b303254f10422964230c94135bbc7917234 mode_with
hash vh1:4a3bca607a804fc8fb8e3fdcd8a7510cc9fa12b555d4713efd4c1ab21fe6215a binder_of
hash vh1:2ae703cb9e06b4e4044ccbbfcec092147b2c62000f4a641efd5b35f83aaeb930 INDEXED
hash vh1:adc400b644fff7ba8e01dab99173934ec120bf340ee9ca09b99a5cae02a3d3d3 Reached
hash vh1:dd20f7588404cdf772646330f446a861eb48c0eeec57540142873ffd16487736 reached_on
hash vh1:5085b3da3bf1e25ae0f28fb3c64421847c7af71477becebae8f98d63b2c793df demands_of
hash vh1:837a8c06d54b84428aece6eb01f59513105988879eb92a79cd1d498962cf28b1 demands_with
hash vh1:970cbb63abaee03b203fe21657c11bc168ac801ee67d21ea823ff4c3a90a79f0 demands_in
hash vh1:d91d0f31b800c33a5aab86108d73e4dcf27fe8d90dbbaf02ac4685bb093976ff Touch
hash vh1:0f7b0cd133713a0fb8235306b717d95a3bcab1e612ecec5b998699a4795ea0bf Mutation
hash vh1:5f1df42a596792fdce7c8b9a348963ff6ba0736afba7e6074b878855d6381efb mutations_of
hash vh1:3b956a50999b5549888a05445b5643a7f4c53daed18a349d40c3e654e66d3fe3 mutations_in
hash vh1:b54ca58210e77962cd37d5b0599767430287de9217aa1bf685c88f684cf37fdc returns_unit
