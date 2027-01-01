# voltaic interface 1.0 — generated, do not edit
edition 4.0
expr_text : &Expr -> u8 -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, required owned, indent owned, source owned
argument : &Expr -> usize -> &str -> String ! mut first + mut text + diverge @ expr owned, indent owned, source owned
is_unit : &Expr -> bool @ __vlt_a0 shared
stands_alone : &Expr -> bool ! diverge @ expr shared
opens_a_chain : &Expr -> bool ! diverge @ expr shared
can_drop_paren : &Expr -> u8 -> bool ! diverge @ inner shared, required shared
contextual_name : &Expr -> bool @ expr shared
comma_list : &[Expr] -> usize -> &str -> String ! diverge @ items owned, indent owned, source owned
elements_text : &[Expr] -> u8 -> usize -> &str -> String ! diverge @ items shared, first shared, indent shared, source shared
held_record : &Expr -> usize -> &str -> bool ! mut first + mut text + diverge @ item shared, indent shared, source shared
comprehension_text : &Expr -> &[Qualifier] -> Container -> usize -> &str -> String ! mut first + mut text + diverge @ element shared, qualifiers shared, container shared, indent shared, source shared
above_bitor : u8
list_text : &[Expr] -> usize -> &str -> String ! diverge @ items owned, indent owned, source owned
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
hash vh1:a0b4a8a8dd2012ce24e2c41381997407e226bb03f7a5e55f6044e5dc6694d076 expr_text
hash vh1:811993816590854c4caa595268bb7d912ca13c2a5eaa786c3461d7740b9ba9f1 argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:f4ae32ce45d52bf878a8a19001f45316fe7e174d92643be9853b89f2b57b07ec stands_alone
hash vh1:b5e438e0734a113bdcbd63bfcd9a6acb344ffab6128496f78b0b15edef020ed3 opens_a_chain
hash vh1:d148c0d13175ff4876a3c9ec91055388b537adddc0384a3edf2e1d022488b6cc can_drop_paren
hash vh1:998369bd1ccefd9edc52a4cb5aa31e2a4171ae6b510bfac2908915fc611b1b1d contextual_name
hash vh1:72ce284a7f4ea0f6f532ab0282eb5002076fb52ee5107cd0a155cb1c394a6ed6 comma_list
hash vh1:02d240f2e25d00daa2e11e1d96ff910b8718633c6c41820ece44953e076fc14e comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:6e95d3beb56b5047c4ecb8c76c2aad53d6fd299ad6ab9f8469fc4b849b59c3c9 list_text
hash vh1:ed033a372e7faa4d811215c0c7909c87758dd51ebc413f3c58c832a5191c0bf8 dollar_text
hash vh1:37cd35fe12dc68b21e7ce9b7b74dea87d23a9824f467c1ae29ec9c00d7803d09 head_text
hash vh1:676b28cee3cef643e2d12912b1a205eababee1ff2967b80eb3ef4ce89df5456c function_text
hash vh1:6ff49ad33b84c32001df4203de3021e0d61d1c4d202137cb06438f96cecb436d method_parts
hash vh1:727b4d48bf6fff84f7c64744e2c47ae63ed614d682e804c36ddcbe7452f09752 receiver_first
hash vh1:8eadd78ed6b411446c35d705a0d3498acedc94f72e0d5c96b01c0e51ba495f65 receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:56577e80e3073aa18303b942891c79c9bfb4bd474eea4a89ba39170191a18b6d leads_a_chain
hash vh1:b6e6112a0e71dab8f542ca283483780e62ea797c712ab7156fed7da4da1253e5 takes_a_dollar
hash vh1:210cbdf87ea5742ed2265f811eea3b47fb1609cb9378ed4939f8b9595d03247f folds_a_dollar
hash vh1:d19403d6540425f867c0aac8b9e863cf57adfcb43a41879759a173a658cdca2c labelled
hash vh1:ca3deb55b9ab9ee2cec57ff64207d14dea85cc7d24d71a4b9e2d9cdb2c327ff4 is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:61a31f6fedfe8cff583be2b6f1fe71be6d2c9181fe1023c316d319633c94fd23 field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:5ba446bf58bb207f8e04cb199be9230d838ae0f8cdb94daa0b9fb2837d1b570f lambda_text
hash vh1:e9495a9ea7262c6732ae69f07941a240258b734af5833584aaf9e346c06592cf param_text
hash vh1:8477ff3dc7718a072f9bf1029b67e088e1777eeb5f8eedc0d7abd07e62fe56d0 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:e65c3c2441905dcfe7551f6af8a7ac895d950cfde2e3499b515df546404f1742 macro_call_text
hash vh1:2e67e44ff6d2166b73ea2dc025728583a3a9a21527b4ea4198adcf47820e0e8d operand
hash vh1:1b6b64610883419fcf7f12ed30c4756554281f32f98f73b3c32465693ffdceb3 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:ab6dd53742c01b4b0cac68550306490a413cac7e11dffe7ded821e41ab9ad11e open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:2e3ddf5b241564868f2f74ffab81d75b9c789dca53011d6fabec19ca06543eef receiver
hash vh1:1623aac167715390294ecfbf3f82fceea4937a5364ae4dfb716f0d12fcbd019e no_real_arguments
hash vh1:f61353614fab212b0aab5843beee9b5bae863baab5633f3cabb9ca576c03bd29 takes_a_postfix
hash vh1:d3f1bd99740c97a38357efa213253b48844b475e6c3f64cc25ef7fd9029af4bd record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:e1645040023081c47917956874d8594589f6ed63cff8c4fe8d17ae9258d28392 macro_verbatim_text
hash vh1:c5148d5bede48c8784833c1bf49c7f97b92fbe353b853d3761f13ff210fb5ea8 section_text
hash vh1:f7392dfc9814a435bb62fcabf6d4a5b445cac6b77b9ef78ed0ae6c3b33354220 bit_operand
hash vh1:647ba8dadc8b1071f70e532e733f552ce9c942df34c1ce21be507c6d9336b005 labelled_record
hash vh1:504501c9eb9c5d2410ca28b45a51ac25ab3631840e76bb327948f9682b7c3660 labelled_text
hash vh1:93e44279ba64c311d57a9c5ef7e1fb0d8a309e7211e57021fccb9971bd4dba3a implied_field
