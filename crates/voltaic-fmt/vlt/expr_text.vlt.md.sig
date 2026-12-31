# voltaic interface 1.0 — generated, do not edit
edition 4.0
expr_text : &Expr -> u8 -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, required owned, indent owned, source owned
argument : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, indent owned, source owned
is_unit : &Expr -> bool @ __vlt_a0 shared
stands_alone : &Expr -> bool ! diverge @ expr shared
opens_a_chain : &Expr -> bool ! diverge @ expr shared
can_drop_paren : &Expr -> u8 -> bool ! diverge @ inner shared, required shared
contextual_name : &Expr -> bool @ expr shared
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
hash vh1:b16550b2eeca9c1c1ce8f4dde09a1ae6dc4eda274dd13a6988ef316fdcaac832 expr_text
hash vh1:29e702cf2e2a929e3626f2a290fcf727a41be5d4b3c5f427872457e716c7a060 argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:583e1c6c4513bfbb36cb5dd5f9b097ccacd5e32384f2fdd68bfa8631d787aa2d stands_alone
hash vh1:9c6b5ed7fe20de43d484e5dee95c52446b6537646fe9edba1698ee745a7a8bb3 opens_a_chain
hash vh1:3e110dd2364981bebaa654f9b733d298635d59f8cb7a647a13514c40f1c59750 can_drop_paren
hash vh1:998369bd1ccefd9edc52a4cb5aa31e2a4171ae6b510bfac2908915fc611b1b1d contextual_name
hash vh1:34dfb3465c6478e62a4f611ef333ad4300f3a12bc9404207f9ac0df6f331ea14 comma_list
hash vh1:f0cd6b81fbfe8214c07cb1dbe8fcc8ec3ed73474bc9a7825af37650bd49c4fdf comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:8a890a3c214a5a5e8e3a61f85beddf9ba4dbff1532a16b31d481d70ff0584ca5 list_text
hash vh1:c820f867efca2f5af8cd94b0bc2cdbe3672123b8245d1c517f0aa7de522f25fa dollar_text
hash vh1:94bf70298d39b3c4f86ac15c32829c26f01d9de6cf38c3d9b662843bfb1bcb20 head_text
hash vh1:8dbd63a7cfab43812e2f140cf686b14c94c9bed55e63f15a320525b9464cc88f function_text
hash vh1:6ff49ad33b84c32001df4203de3021e0d61d1c4d202137cb06438f96cecb436d method_parts
hash vh1:7022351e33be947728a1f3fca438e80dea61acfa468a92942c4ff1e6aa073f63 receiver_first
hash vh1:8ee2500f8565b5076f753502ad4ea675f2e4fd0bf809ab035c5fafbd97c3bc82 receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:27ecee7c6b2610cfd3da8ed057c85e239e9555e7971082b4b957247a59a9d397 leads_a_chain
hash vh1:3797387c40086bc3e0e83b8b0a44f0228f0581e4b9ad8846ef12d6e1da9d315c takes_a_dollar
hash vh1:9ac9cf7ec477f76aec431d3923a9bc9542f8d163bb22916a55edc6994f7c30a9 folds_a_dollar
hash vh1:51510589041531801b8d4a68f4cdb2abf9b94074ad9395f3d4b13fb9eea797ab labelled
hash vh1:9eb4f67e4cbcf40ba3a925e122e2f02b59f580326de24a4ebc923101df05792f is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:dd9fd6a5e68a5ce37650b9b34a35ee7aaf0439ba1117b0d3403ee5bee91376c8 field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:97619fb8bb587fa9602781ee8b8d19587e31f7a6b2ac3390d5d9b2f18e4ea82b lambda_text
hash vh1:e048e6e3dfa2c19098ee384b63c9d04e9a74a1064deea83cfd78c2aad81482b2 param_text
hash vh1:8477ff3dc7718a072f9bf1029b67e088e1777eeb5f8eedc0d7abd07e62fe56d0 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:944e712430e52403fbdf8890a61fe0492c88057a4435084a8debcaf938350e3c macro_call_text
hash vh1:0d4c8d78da94f5cbf14090b463a746f6d5fcc244d49ad0a76758720c86824a49 operand
hash vh1:f9632c3c4b1b9071a993702d79cd4834d2a975bd630b582b26b5416f89ff0f83 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:e536050dfdfe981ba1817013c1fa0a01489c6e49300f8f3e9f34837a2942f840 open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:9e43222838f85dd0c08274b1db18cf4911be178743a974b2638603f3fa6eaee1 receiver
hash vh1:1623aac167715390294ecfbf3f82fceea4937a5364ae4dfb716f0d12fcbd019e no_real_arguments
hash vh1:f99f6cc62659ab7108961ac74bf43b541f0c8c2cfedd06c3b1acca06f79f25b8 takes_a_postfix
hash vh1:8eddb01a6d1a10b6f4c86df01c6fb752d8803738c88bb3d08772dd3358061d0e record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:e1645040023081c47917956874d8594589f6ed63cff8c4fe8d17ae9258d28392 macro_verbatim_text
hash vh1:b0aca4575e44c8c7b9bf06ff8819e210d9aa7f6721ec8870b9ca47672ad4e310 section_text
hash vh1:a2b078ca3e44873a4aa677af76db51ef074cae8e4f5d632be2ceb797f63f4b8f bit_operand
hash vh1:c04e43560cb43baa4037d9f0bd098acba730a47209d14304e0363d0b56c51b81 labelled_record
hash vh1:040aa85bcd4a4cd16009e3ba71606fe48d355994c92e9a5f0232a17898a15b1c labelled_text
hash vh1:84f2984a3fc69daa4f69091c8b18fe19fc79b0175224e7e3e78561a124367c89 implied_field
