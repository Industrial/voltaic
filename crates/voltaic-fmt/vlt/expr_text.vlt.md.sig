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
hash vh1:5390b966156658658cfa360adb4693b3840e86c0c65c80cc28c1f5a36c508ba9 expr_text
hash vh1:b65387efa566a9d0ada9d62aab53f86a749e31456935c31800ba8db770d87405 argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:19b298206d259aeefdbf39c92c3df9f23c2f5551d6a75b5f8c50cb1c2f2d7820 stands_alone
hash vh1:df9067aa35d89091d1fdf6dd0082549b4f573cf979375f066552e99d8529c833 opens_a_chain
hash vh1:73826040854db890e67f01d6c4e6f3d083fead82ce2deeb9aef018c7d988c0fc can_drop_paren
hash vh1:9995c79d4c173beb7857d5288f7ebce37c081befbd76a664ec07c24e6715f793 comma_list
hash vh1:253f75028eeb316fd35cfa10d6c493f92321b8bdf054478a4ad5a78a56e0a146 comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:de5db7dc05acad1f74aeb6bee585e96f9c7b80a2297d81e18e597384d645fe2c list_text
hash vh1:f648235ddde50afc6e65a792b00861fc335952e84273bd68ccb57f7681e633ca dollar_text
hash vh1:e22c488d96c06cede4c82f0952e544c82fbf1698552e49ff940c3703dca9eb8c head_text
hash vh1:b54bcc664868f4b49665e779f4c9b12fa931526678ef4b396eff5a972a5f0576 function_text
hash vh1:bd309617219bd5f3e918deedc38bea7883edbafb5533c7ceed903fba1ca324e6 method_parts
hash vh1:7a07ed6813a8781bc904726bf5872245560de3563d903a659d4094821b2accdd receiver_first
hash vh1:221e3f6d744dc996eba393d1149ca49bd567a8f6a1a4aeb1e32fefa5873680e6 receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:3e8c752f31a24b96ba17ebc2805b315ce0dcbc4dd4b02515a14a657c43d09fbe leads_a_chain
hash vh1:a0fccaf180a6c08ac8a034725bac54edd6ffa4ead8485c51aadefdb13ea3faf0 takes_a_dollar
hash vh1:8a8881f48cd5a1a35dd3d3e0d4bcf0a1e7f8e1b7e7e049fa01b7ebe40c05138e folds_a_dollar
hash vh1:51510589041531801b8d4a68f4cdb2abf9b94074ad9395f3d4b13fb9eea797ab labelled
hash vh1:3773ea8de114c3a600d4ee04b765b8a3c9eb90f4b5a893b26f86909d21367db8 is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:61ca375f79de02c3e5e47ea4c09f6bd1f899b80e7dfd810206b28c7d6d95d3d5 field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:ca81101cb108d727f4b138cef7a06a08e4d7199a3dad35bf2f6792b11b4fde7f lambda_text
hash vh1:3fcd8c41e867e0e5f81042c903c043c761a0466ff0a711120c849ca4c7f247b8 param_text
hash vh1:c04f49f743fd337e79eb800e7e138e2bc7451c4fd48db3835e2c1fad6b4c8c88 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:89b041a857e887eb2954600f4472d142475cb68c38ac7169f39076b5624898ab macro_call_text
hash vh1:3f6a90c2cf5e5c101031910a806d1c31d19336057b8ebb98066cde0113ef0caf operand
hash vh1:adb4759d75c21b249c69213f6abb143620627334e454d78d7bd5f7e82136cfe2 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:d1be22631dd70ffd81ff69057e6d96476212bd90c8e87230c0692f00fce15bee open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:25ca6e1a8e9cfe012c59b0bfc38dbc2e173639a623fd9c847c34893b53fe8873 receiver
hash vh1:3ba06c3c85de9405d5fb91dca630407ef653ef793a6242b62c8037d9729f0597 no_real_arguments
hash vh1:e75c8b47db276bf1e44fab0bacea84b486e01f9fb78532fbf34076b5bb6a555d takes_a_postfix
hash vh1:e4a9b6a653798208aedc20e396dbf28122a72766bcd583b17b8d827f36b46e86 record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:8755cf4af3a1698f02bead0928afcbb33a2a133f93dc45262b13e1f40bd90ed8 macro_verbatim_text
hash vh1:c761538b3acfe8b053d66ce9e3be7332be4327334af551a6c620ca2ceb6d8dc3 section_text
hash vh1:4503a940aa058de1c734f268c03b757edf14d60c676d99183a3abe206b2a2dd0 bit_operand
hash vh1:c04e43560cb43baa4037d9f0bd098acba730a47209d14304e0363d0b56c51b81 labelled_record
hash vh1:97e76ad2871acb3e9f7f23cb110cc90d2c5afe26809872ad32d16e73a08027b5 labelled_text
hash vh1:84f2984a3fc69daa4f69091c8b18fe19fc79b0175224e7e3e78561a124367c89 implied_field
