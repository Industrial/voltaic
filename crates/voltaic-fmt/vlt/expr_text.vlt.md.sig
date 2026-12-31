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
hash vh1:353eec23563f41e84a1fe0b859c616b03f3d70bcc01bfb861377184a69a521b9 expr_text
hash vh1:f6093db0cbc16d3f9c13c62ba070eac887ea7d3961a6d86cabc1012ed66c4e20 argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:583e1c6c4513bfbb36cb5dd5f9b097ccacd5e32384f2fdd68bfa8631d787aa2d stands_alone
hash vh1:9c6b5ed7fe20de43d484e5dee95c52446b6537646fe9edba1698ee745a7a8bb3 opens_a_chain
hash vh1:3e110dd2364981bebaa654f9b733d298635d59f8cb7a647a13514c40f1c59750 can_drop_paren
hash vh1:9c5c72eae05189cf6c148dcb811337aec9c94b73de27663a5a96234a4c25cdb0 comma_list
hash vh1:9516d08513c27dea6b23215ecab351b46fde10cae174b68d852f0bf00396e70d comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:7be51545449713ecde510b062efca46cb97e71f991e24380e6663ee3d59d8236 list_text
hash vh1:b0d34decfbc02a15c5c6b7cd70f3f3992ce1bd888348b6a3cf9e48dff95122f7 dollar_text
hash vh1:2e78ae25d689e49738c070fee5567ca9675edf14ef0290ee9453970db228c855 head_text
hash vh1:a602b5a566f7d1db3143d851fbcc4a38424c9bf5ac008e27c0010fa2fb921492 function_text
hash vh1:6ff49ad33b84c32001df4203de3021e0d61d1c4d202137cb06438f96cecb436d method_parts
hash vh1:7022351e33be947728a1f3fca438e80dea61acfa468a92942c4ff1e6aa073f63 receiver_first
hash vh1:883b030e191d5ee98da3126a2bef11af319f2ece7bfb13bc204712bc619c31d1 receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:27ecee7c6b2610cfd3da8ed057c85e239e9555e7971082b4b957247a59a9d397 leads_a_chain
hash vh1:3797387c40086bc3e0e83b8b0a44f0228f0581e4b9ad8846ef12d6e1da9d315c takes_a_dollar
hash vh1:9ac9cf7ec477f76aec431d3923a9bc9542f8d163bb22916a55edc6994f7c30a9 folds_a_dollar
hash vh1:51510589041531801b8d4a68f4cdb2abf9b94074ad9395f3d4b13fb9eea797ab labelled
hash vh1:9eb4f67e4cbcf40ba3a925e122e2f02b59f580326de24a4ebc923101df05792f is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:b6bd769df0444f78091c1a4fd0a56d54984807533dd1cf73c65c82e79fac30bb field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:02378edf4a88fd6cd3926a6d39525820aac65f50353e52432a9c4338038c8042 lambda_text
hash vh1:8b68c94aeb469f182abe93abf9631d9358377ef4fa3e6c04c1f3e8ccdf751af3 param_text
hash vh1:8477ff3dc7718a072f9bf1029b67e088e1777eeb5f8eedc0d7abd07e62fe56d0 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:7506c93659b32806d35df1cfaadd1e43778d39dd70d0ed041ba9e750a4081045 macro_call_text
hash vh1:0958917450fb315ba1fb7901fc06a8ab3fa15a683b01b572e7a239f02a96f041 operand
hash vh1:f9632c3c4b1b9071a993702d79cd4834d2a975bd630b582b26b5416f89ff0f83 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:e536050dfdfe981ba1817013c1fa0a01489c6e49300f8f3e9f34837a2942f840 open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:86ce822ccbf96fb1d1a8cfa628e81491bbfb7f7e715476dc2e0d7ae9505603c7 receiver
hash vh1:1623aac167715390294ecfbf3f82fceea4937a5364ae4dfb716f0d12fcbd019e no_real_arguments
hash vh1:f99f6cc62659ab7108961ac74bf43b541f0c8c2cfedd06c3b1acca06f79f25b8 takes_a_postfix
hash vh1:5fe3283b7ac70eb79128c577cd6cbbe6b9a5b40884d31117afa4be2a4784b018 record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:e1645040023081c47917956874d8594589f6ed63cff8c4fe8d17ae9258d28392 macro_verbatim_text
hash vh1:f3b8baa9f36f6e31ffd768008190769272a4fdeeddd9ae0fe4e1d39215198d94 section_text
hash vh1:9e2c89278bd7ee3bcb819d9055da698399d7a814b24599a0f5469c65f32bebb9 bit_operand
hash vh1:c04e43560cb43baa4037d9f0bd098acba730a47209d14304e0363d0b56c51b81 labelled_record
hash vh1:49f2767f0afa35cc9bcd751f9990eed42a9374c775d1826149479d32759735a4 labelled_text
hash vh1:84f2984a3fc69daa4f69091c8b18fe19fc79b0175224e7e3e78561a124367c89 implied_field
