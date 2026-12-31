# voltaic interface 1.0 — generated, do not edit
edition 4.0
expr_text : &Expr -> u8 -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, required owned, indent owned, source owned
argument : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, indent owned, source owned
is_unit : &Expr -> bool @ __vlt_a0 shared
stands_alone : &Expr -> bool ! diverge @ expr shared
opens_a_chain : &Expr -> bool ! diverge @ expr shared
can_drop_paren : &Expr -> u8 -> bool ! diverge @ inner shared, required shared
comma_list : &[Expr] -> usize -> &str -> String ! diverge @ items shared, indent shared, source shared
comprehension_text : &Expr -> &[Qualifier] -> Container -> usize -> &str -> String ! mut first + mut text + diverge @ element shared, qualifiers shared, container shared, indent shared, source shared
above_bitor : u8
list_text : &[Expr] -> usize -> &str -> String ! diverge @ items shared, indent shared, source shared
dollar_text : &Expr -> &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ callee shared, arg shared, indent shared, source shared
head_text : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, indent owned, source owned
function_text : &Expr -> u8 -> usize -> &str -> Option<String> ! none + mut first + mut text + diverge @ expr shared, required shared, indent shared, source shared
method_parts : &Expr -> Option<(&Ident, &[Expr])> ! none @ expr shared
receiver_first : &Expr -> Option<(&Ident, &Expr, &[Expr])> ! none + diverge @ expr shared
receiver_first_text : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, indent owned, source owned
is_hole : &Expr -> bool @ __vlt_a0 shared
leads_a_chain : &Expr -> bool ! diverge @ expr shared
takes_a_dollar : &Expr -> &[Expr] -> bool ! diverge @ callee shared, args shared
folds_a_dollar : &Expr -> &[Expr] -> bool ! diverge @ callee shared, args shared
labelled : &[Expr] -> bool @ args shared
is_compound : &Expr -> bool ! diverge @ __vlt_a0 shared
unparen : &Expr -> &Expr @ expr shared
field_callee_text : &Expr -> usize -> &str -> Option<String> ! none + mut first + mut text + diverge @ callee shared, indent shared, source shared
field_read : &Expr -> bool @ __vlt_a0 shared
lambda_text : &[Param] -> &Expr -> bool -> usize -> &str -> String ! mut first + mut text + diverge @ params shared, body shared, is_move shared, indent shared, source shared
param_text : &Param -> String @ param shared
literal_text : &Expr -> &str -> String @ expr owned, source shared
stored : &Expr -> String @ __vlt_a0 shared
macro_call_text : &str -> &[Expr] -> usize -> &str -> String ! mut first + mut text + diverge @ name shared, args shared, indent shared, source shared
operand : &Expr -> u8 -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, required owned, indent owned, source owned
bare_construction : &Expr -> usize -> &str -> bool ! mut first + mut text + diverge @ expr shared, indent shared, source shared
chain_text : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ expr shared, indent shared, source shared
power_of : &Expr -> Option<u8> ! none + diverge @ expr shared
reaches_right : &Expr -> bool ! diverge @ expr shared
open_on_the_right : &Expr -> bool ! diverge @ expr owned
deref_text : &Expr -> &str @ __vlt_a0 shared
receiver : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, indent owned, source owned
no_real_arguments : &[Expr] -> bool @ args shared
takes_a_postfix : &Expr -> bool ! diverge @ expr shared
record_text : &Expr -> &[FieldInit] -> Option<&Expr> -> usize -> &str -> String ! mut first + mut text + diverge @ head shared, fields shared, base shared, indent shared, source shared
rust_hatch_text : &str -> usize -> String @ code shared, indent shared
macro_verbatim_text : &str -> char -> &str -> bool -> usize -> String @ name shared, open shared, body shared, indented shared, indent shared
section_text : &Section -> usize -> &str -> String ! mut first + mut text + diverge @ section shared, indent shared, source shared
opens_as_prefix : &BinaryOp -> bool @ op shared
is_if : &Expr -> bool @ __vlt_a0 shared
is_bitwise : BinaryOp -> bool @ op shared
is_arithmetic : BinaryOp -> bool @ op shared
mixes_bits : BinaryOp -> BinaryOp -> bool @ outer shared, inner owned
bit_operand : BinaryOp -> &Expr -> u8 -> usize -> &str -> String ! mut first + mut text + diverge @ outer shared, expr owned, required owned, indent owned, source owned
keeps_bit_paren : BinaryOp -> &Expr -> bool @ outer owned, expr shared
operator_text : BinaryOp -> &Expr -> &Expr -> String @ op shared, lhs shared, rhs shared
keep_tests : &Expr -> () @ expr shared
call_operand : BinaryOp -> &Expr -> u8 -> usize -> &str -> String ! mut first + mut text + diverge @ op owned, expr owned, required owned, indent owned, source owned
not_operand : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ inner owned, indent owned, source owned
bare_lambda_text : &[Param] -> &Expr -> bool -> usize -> &str -> String ! mut first + mut text + diverge @ params shared, body shared, is_move shared, indent shared, source shared
bare_param_text : &Param -> String @ param shared
labelled_record : &Expr -> bool @ expr shared
labelled_text : &Expr -> &[FieldInit] -> Option<&Expr> -> usize -> &str -> String ! mut first + mut text + diverge @ head shared, fields shared, base shared, indent shared, source shared
value_below : &Expr -> bool @ held shared
label_operand : &Expr -> bool ! diverge @ e shared
implied_field : &Expr -> bool @ __vlt_a0 shared
hash vh1:e3307a3238f1ef5a28925225421ef6659b33157556652b6b187795b26ca578b7 expr_text
hash vh1:590517b159e7434ec50e88f97ffdb69cc3ab57af3f6908fec4159018edda0d97 argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:583e1c6c4513bfbb36cb5dd5f9b097ccacd5e32384f2fdd68bfa8631d787aa2d stands_alone
hash vh1:9c6b5ed7fe20de43d484e5dee95c52446b6537646fe9edba1698ee745a7a8bb3 opens_a_chain
hash vh1:3e110dd2364981bebaa654f9b733d298635d59f8cb7a647a13514c40f1c59750 can_drop_paren
hash vh1:c7162dbc7d0e1ebd65981ee3543753dd74aa35936076a3b08a50ffc4d9282e14 comma_list
hash vh1:507b3df3addb77664635b8e20b2d74fa2d6635a160c85ba126c26befde76c29d comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:bebc7680404745c8de7b2b345caae62b6f20ea26003d021cd51646320600e5da list_text
hash vh1:a19e156dd2d3b74c68f264e2f26a3e5b78fd7db3e2abe0d609848831f5fe81b4 dollar_text
hash vh1:0bcefdcd5e965813e5b6b4819e766b0af451aefa786590b85a8427b203ba7d30 head_text
hash vh1:945fb0645a8a08bd4476cba9cb31b55a065be7e48e78ad121e50c2a8e10ba2f6 function_text
hash vh1:6ff49ad33b84c32001df4203de3021e0d61d1c4d202137cb06438f96cecb436d method_parts
hash vh1:7022351e33be947728a1f3fca438e80dea61acfa468a92942c4ff1e6aa073f63 receiver_first
hash vh1:9cf67ec5f4ce3bb60f6381c0fc989272462382ff6ba15db4803242b763332425 receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:27ecee7c6b2610cfd3da8ed057c85e239e9555e7971082b4b957247a59a9d397 leads_a_chain
hash vh1:3797387c40086bc3e0e83b8b0a44f0228f0581e4b9ad8846ef12d6e1da9d315c takes_a_dollar
hash vh1:9ac9cf7ec477f76aec431d3923a9bc9542f8d163bb22916a55edc6994f7c30a9 folds_a_dollar
hash vh1:51510589041531801b8d4a68f4cdb2abf9b94074ad9395f3d4b13fb9eea797ab labelled
hash vh1:9eb4f67e4cbcf40ba3a925e122e2f02b59f580326de24a4ebc923101df05792f is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:cf4f6e5f36ff7a1ea69542b502842167ba76ce6134649b7eb4bf1bfe02e58fa2 field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:3e4dde9e88b2be453ce764dea9f589897de2a86453dc3a8120b18dd49b5d3075 lambda_text
hash vh1:8b68c94aeb469f182abe93abf9631d9358377ef4fa3e6c04c1f3e8ccdf751af3 param_text
hash vh1:8477ff3dc7718a072f9bf1029b67e088e1777eeb5f8eedc0d7abd07e62fe56d0 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:faeafdbc7d2153a9a28f8673ac12dc47a0b7478755dce159881d60d265b5cbb6 macro_call_text
hash vh1:6412b3f98c9bb1007cdd3230e6b50b81ad40553a61ddf05ea7c7bff4574fb6d8 operand
hash vh1:f9632c3c4b1b9071a993702d79cd4834d2a975bd630b582b26b5416f89ff0f83 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:e536050dfdfe981ba1817013c1fa0a01489c6e49300f8f3e9f34837a2942f840 open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:83a3c22e7b58ec974b9a2c310c67b84b63fa035a33fba6a07ad7f8ebdf83ec43 receiver
hash vh1:1623aac167715390294ecfbf3f82fceea4937a5364ae4dfb716f0d12fcbd019e no_real_arguments
hash vh1:f99f6cc62659ab7108961ac74bf43b541f0c8c2cfedd06c3b1acca06f79f25b8 takes_a_postfix
hash vh1:6cc9315bf9f5d9e395f91d1c944b7bbaf7a3ca57ec502c59bfa5a526b6ecc8cc record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:e1645040023081c47917956874d8594589f6ed63cff8c4fe8d17ae9258d28392 macro_verbatim_text
hash vh1:76272299220b42a5295da3aecbaefb27d41b65294ddb524525a45cb4b598b532 section_text
hash vh1:e163a32602699199dc080148b77bae893e743cc5ee371244f01c1d389f65eceb bit_operand
hash vh1:c04e43560cb43baa4037d9f0bd098acba730a47209d14304e0363d0b56c51b81 labelled_record
hash vh1:f2bd0e925c8c901fadb3b86a7fc9069b426f52185209709833b4636322a8e16d labelled_text
hash vh1:84f2984a3fc69daa4f69091c8b18fe19fc79b0175224e7e3e78561a124367c89 implied_field
