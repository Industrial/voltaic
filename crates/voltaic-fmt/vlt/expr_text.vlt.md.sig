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
hash vh1:59971f22487fd1058234c36443032b44dfe80ed66e0b92c2e83a225d1bfc4346 expr_text
hash vh1:c87fbe8bb65cfa854788793072cb95173c0e976f66527d739f1ce14c6dadf4d0 argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:19b298206d259aeefdbf39c92c3df9f23c2f5551d6a75b5f8c50cb1c2f2d7820 stands_alone
hash vh1:df9067aa35d89091d1fdf6dd0082549b4f573cf979375f066552e99d8529c833 opens_a_chain
hash vh1:73826040854db890e67f01d6c4e6f3d083fead82ce2deeb9aef018c7d988c0fc can_drop_paren
hash vh1:bf01e2ddc536346cc76703a0baadeba3bc0452d889ea8d95d1afea32d01c9e4f comma_list
hash vh1:92030440d31725402501a2cce6bc37994c9fff5b0c21638d12af6fc19b9c817d comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:c439027d4b86ae271fcc379895d59e7293284abca99acb66a0547c551c076708 list_text
hash vh1:7361e677122136f09b523ccc36a229cc11ef8aa5c2d22739e20e677110014533 dollar_text
hash vh1:1fe60f80a1c5b976f56aec4e0d9b12ff7a300c674e36e30dfd075155ecc586cc head_text
hash vh1:09d44e468ede7cab384b7fafce2ca14638df583d799ee689cd2840650bef65d8 function_text
hash vh1:bd309617219bd5f3e918deedc38bea7883edbafb5533c7ceed903fba1ca324e6 method_parts
hash vh1:7a07ed6813a8781bc904726bf5872245560de3563d903a659d4094821b2accdd receiver_first
hash vh1:6a71696a9f479a78cfb445669416c207fa2c0a5fc09130af3d39308d01e6d832 receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:3e8c752f31a24b96ba17ebc2805b315ce0dcbc4dd4b02515a14a657c43d09fbe leads_a_chain
hash vh1:a0fccaf180a6c08ac8a034725bac54edd6ffa4ead8485c51aadefdb13ea3faf0 takes_a_dollar
hash vh1:8a8881f48cd5a1a35dd3d3e0d4bcf0a1e7f8e1b7e7e049fa01b7ebe40c05138e folds_a_dollar
hash vh1:51510589041531801b8d4a68f4cdb2abf9b94074ad9395f3d4b13fb9eea797ab labelled
hash vh1:3773ea8de114c3a600d4ee04b765b8a3c9eb90f4b5a893b26f86909d21367db8 is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:6965b52dbcabd47a026d51d1e37df61e8be9cc5e689b4a3192f3b2c9495e991b field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:139b3667ed8a6a352a19f3ccf71262f7e8989f2447c15fb36f3012afe1f5606a lambda_text
hash vh1:3fcd8c41e867e0e5f81042c903c043c761a0466ff0a711120c849ca4c7f247b8 param_text
hash vh1:c04f49f743fd337e79eb800e7e138e2bc7451c4fd48db3835e2c1fad6b4c8c88 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:d81f7a7779582628dd36b95b1cfb7204e995e0ffa50dea08f9fb199e7fbe341b macro_call_text
hash vh1:bbbc9bcb007829bf81cac4b55efe74ab4911988e4b1739473e307269d8ba9f17 operand
hash vh1:adb4759d75c21b249c69213f6abb143620627334e454d78d7bd5f7e82136cfe2 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:d1be22631dd70ffd81ff69057e6d96476212bd90c8e87230c0692f00fce15bee open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:5348f92b5b2e1d25aa0ee7e92aa1d2f99262bc8f5a98867431800d1648ae119a receiver
hash vh1:3ba06c3c85de9405d5fb91dca630407ef653ef793a6242b62c8037d9729f0597 no_real_arguments
hash vh1:e75c8b47db276bf1e44fab0bacea84b486e01f9fb78532fbf34076b5bb6a555d takes_a_postfix
hash vh1:7035ed1247912a028886d212119fcc9302c7c6daf0af02362e3d8289a325faff record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:8755cf4af3a1698f02bead0928afcbb33a2a133f93dc45262b13e1f40bd90ed8 macro_verbatim_text
hash vh1:5d6b540082a3d9ac62a85634956d5c66e15d355b0ff7bf24188832eb04dcb126 section_text
hash vh1:1814e42911105b22f3c03ccc2c76909d2a4767dde6bc74394b14fce462a93373 bit_operand
hash vh1:c04e43560cb43baa4037d9f0bd098acba730a47209d14304e0363d0b56c51b81 labelled_record
hash vh1:5d1ab6c83da8a81c216ae55b2f9fc58fb7506bf250bd3ae858738a3256df4d2b labelled_text
hash vh1:84f2984a3fc69daa4f69091c8b18fe19fc79b0175224e7e3e78561a124367c89 implied_field
