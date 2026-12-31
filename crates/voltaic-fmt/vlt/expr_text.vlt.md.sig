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
hash vh1:fd44e82ce49af99ec31b999fd173c95cc8643683cc22bcec09c0a785089c608e expr_text
hash vh1:f0fb53ab01ebd5ebc77a87730d27aaee50efedf57af7004abed511362cafdded argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:f4ae32ce45d52bf878a8a19001f45316fe7e174d92643be9853b89f2b57b07ec stands_alone
hash vh1:b5e438e0734a113bdcbd63bfcd9a6acb344ffab6128496f78b0b15edef020ed3 opens_a_chain
hash vh1:d148c0d13175ff4876a3c9ec91055388b537adddc0384a3edf2e1d022488b6cc can_drop_paren
hash vh1:998369bd1ccefd9edc52a4cb5aa31e2a4171ae6b510bfac2908915fc611b1b1d contextual_name
hash vh1:c320a84a95908e30a5f407891be4670a81024b80cf926c89dae58f689e383c5e comma_list
hash vh1:c658a54fe6bff46363066bc2d5c6cc9291babf87882c4f7d74c284c03e3f16b7 comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:15d4538513b8960729a48e5711c2d53f3373fa2f5bcd0a1ed3f512648266b275 list_text
hash vh1:6fb9f00730aaf62a24079e8dbd29d3dce026d0b5f1e9580a0b9915d152d9b89e dollar_text
hash vh1:62ad4c70007eaac7715c7024bcb01035ea72f29e7d6051830382bb9cacd2b287 head_text
hash vh1:ae974dee9bc092d1fe97a18e1851c79f717f0b39e6e78619e795f90a4ccd38ff function_text
hash vh1:6ff49ad33b84c32001df4203de3021e0d61d1c4d202137cb06438f96cecb436d method_parts
hash vh1:727b4d48bf6fff84f7c64744e2c47ae63ed614d682e804c36ddcbe7452f09752 receiver_first
hash vh1:5707e16e5f0235fea9adf4f3148d54c61e0b132dc7ac8481f895a5182b06295d receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:56577e80e3073aa18303b942891c79c9bfb4bd474eea4a89ba39170191a18b6d leads_a_chain
hash vh1:b6e6112a0e71dab8f542ca283483780e62ea797c712ab7156fed7da4da1253e5 takes_a_dollar
hash vh1:210cbdf87ea5742ed2265f811eea3b47fb1609cb9378ed4939f8b9595d03247f folds_a_dollar
hash vh1:d19403d6540425f867c0aac8b9e863cf57adfcb43a41879759a173a658cdca2c labelled
hash vh1:ca3deb55b9ab9ee2cec57ff64207d14dea85cc7d24d71a4b9e2d9cdb2c327ff4 is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:9e1fbb6dde7ad78a9ed46b1487ca51e58976b8597cdbbb8383d2664b40027b38 field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:f7b002330e6d37666b5648601d8c0b094f8da6b73f86f0db689bb061b3510219 lambda_text
hash vh1:e9495a9ea7262c6732ae69f07941a240258b734af5833584aaf9e346c06592cf param_text
hash vh1:8477ff3dc7718a072f9bf1029b67e088e1777eeb5f8eedc0d7abd07e62fe56d0 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:b2f003ae45f2af776eea4be482588ade762522fc98baca9a99c866d20708bd9b macro_call_text
hash vh1:77f8c183888222374faa2d351a310f069c594b2b8c8e2bf6d9ef57db51a1cd42 operand
hash vh1:1b6b64610883419fcf7f12ed30c4756554281f32f98f73b3c32465693ffdceb3 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:ab6dd53742c01b4b0cac68550306490a413cac7e11dffe7ded821e41ab9ad11e open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:fdf29032c927411250b9950961d0776169a2bd3d0881be0c36849905bb42e29a receiver
hash vh1:1623aac167715390294ecfbf3f82fceea4937a5364ae4dfb716f0d12fcbd019e no_real_arguments
hash vh1:f61353614fab212b0aab5843beee9b5bae863baab5633f3cabb9ca576c03bd29 takes_a_postfix
hash vh1:b1a787675017d2dd7fe5ed8e9fe5c0a009d045191027c283639dafcf00b72fb1 record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:e1645040023081c47917956874d8594589f6ed63cff8c4fe8d17ae9258d28392 macro_verbatim_text
hash vh1:b03dbeaecaaa911c4b5da85ca40286d1df9b3520a4c089583b78b4d00e3c9af4 section_text
hash vh1:aba0ff8548820250cf678d2d97cb7f5d406fe9a56e121d318932016a043d53f9 bit_operand
hash vh1:647ba8dadc8b1071f70e532e733f552ce9c942df34c1ce21be507c6d9336b005 labelled_record
hash vh1:9f2060ca399932a03581853622625116b827de45173aba02628693bd9029201d labelled_text
hash vh1:93e44279ba64c311d57a9c5ef7e1fb0d8a309e7211e57021fccb9971bd4dba3a implied_field
