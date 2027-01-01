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
hash vh1:6668a52681bff995d5fc06a3495bb160378f816da459fd158342fa9079432f58 expr_text
hash vh1:426541b9af460d5bbc25e5c07f0c6c894f326c3a43e30f949827051bd76594bf argument
hash vh1:12db0b49833de80f1487d84b1aa71fcf61b664bc7a14cc1a116225453e7da36c is_unit
hash vh1:f4ae32ce45d52bf878a8a19001f45316fe7e174d92643be9853b89f2b57b07ec stands_alone
hash vh1:b5e438e0734a113bdcbd63bfcd9a6acb344ffab6128496f78b0b15edef020ed3 opens_a_chain
hash vh1:d148c0d13175ff4876a3c9ec91055388b537adddc0384a3edf2e1d022488b6cc can_drop_paren
hash vh1:998369bd1ccefd9edc52a4cb5aa31e2a4171ae6b510bfac2908915fc611b1b1d contextual_name
hash vh1:f995d0e3e29f1c33576f06630490a81b5929b3996933f0ee8254353ad38a525f comma_list
hash vh1:76086e363c9f6976a2ecbba876e45b847379167fa6749cbfa02c71bf9632ef26 comprehension_text
hash vh1:57af95eaa65999c45fb7e6691dbde2900d5e6cc37e9a277dd723e692618f1ba4 above_bitor
hash vh1:742b677866cd7f9c50890ce4f28f7d227d0e1acbfed889df4c4037cd2e646eb3 list_text
hash vh1:119a1b95c078d5ad5a4144698fc4e2ca53e483664a20e7654d2cee372bc46b61 dollar_text
hash vh1:1aea974d419080de37a1117ec4540a62b35e140a73d5a7eddb503d793840ed2f head_text
hash vh1:d543dba01008486c7608a898d82934c78113f9430d303246627dfd8168ab4cca function_text
hash vh1:6ff49ad33b84c32001df4203de3021e0d61d1c4d202137cb06438f96cecb436d method_parts
hash vh1:727b4d48bf6fff84f7c64744e2c47ae63ed614d682e804c36ddcbe7452f09752 receiver_first
hash vh1:8204d76de0ee5d90a87f6108fa2d48e09786615ef695558d84627dfa8e6b0de9 receiver_first_text
hash vh1:55316abb35b5a796de853de2d82399be99ee175338260a0f36a01ef0776be5cf is_hole
hash vh1:56577e80e3073aa18303b942891c79c9bfb4bd474eea4a89ba39170191a18b6d leads_a_chain
hash vh1:b6e6112a0e71dab8f542ca283483780e62ea797c712ab7156fed7da4da1253e5 takes_a_dollar
hash vh1:210cbdf87ea5742ed2265f811eea3b47fb1609cb9378ed4939f8b9595d03247f folds_a_dollar
hash vh1:d19403d6540425f867c0aac8b9e863cf57adfcb43a41879759a173a658cdca2c labelled
hash vh1:ca3deb55b9ab9ee2cec57ff64207d14dea85cc7d24d71a4b9e2d9cdb2c327ff4 is_compound
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:742fd74080995d897daee17f9e0031f8a335d586796fabbab22a9a36acb2b72c field_callee_text
hash vh1:195e3fb496d32ba783436af5b3e6c11ac6def5ee2fe55c7d165d5512a1fcdabc field_read
hash vh1:529af1a0d1b3bc82e3e001ff829eec9afa2de5d042ba267c48bd6a45c023e6f8 lambda_text
hash vh1:e9495a9ea7262c6732ae69f07941a240258b734af5833584aaf9e346c06592cf param_text
hash vh1:8477ff3dc7718a072f9bf1029b67e088e1777eeb5f8eedc0d7abd07e62fe56d0 literal_text
hash vh1:ee10df6a87cde81b2519ba24ae7be6fd7bf917e8685ab214d58a8ef674e77741 stored
hash vh1:7f062a31be849f623cd66c0318238f5cd2f627b5a4886fe2e008ed7fdc6ce088 macro_call_text
hash vh1:34129bf3d669a03c85b6706d3916e6e6e84e9b4763ef48dadaed9e294f24784e operand
hash vh1:1b6b64610883419fcf7f12ed30c4756554281f32f98f73b3c32465693ffdceb3 power_of
hash vh1:c251e7d5d84f124d655759f86094454af46736eb3e1b4882b5fb98c89a0273eb reaches_right
hash vh1:ab6dd53742c01b4b0cac68550306490a413cac7e11dffe7ded821e41ab9ad11e open_on_the_right
hash vh1:9dbb907043df20479adaeee2ab5f13a465f9acc98a79513cdf067d37e42d8222 deref_text
hash vh1:eb8a866b1aac6af97e5d0b8d52b7030d0df0177440527320ac377cda6ab2c054 receiver
hash vh1:1623aac167715390294ecfbf3f82fceea4937a5364ae4dfb716f0d12fcbd019e no_real_arguments
hash vh1:f61353614fab212b0aab5843beee9b5bae863baab5633f3cabb9ca576c03bd29 takes_a_postfix
hash vh1:e74c79a44629a623903189fea3b6f946a5c173b7d34adeb9de5666a73a4be05e record_text
hash vh1:b90dddfa115f14827111b580557affc4206be33e489276d7c24a474105ca79b6 rust_hatch_text
hash vh1:e1645040023081c47917956874d8594589f6ed63cff8c4fe8d17ae9258d28392 macro_verbatim_text
hash vh1:5ddc8da3827b212682d264bde62795e39691f55d7bcaebec0a2a3f703736729b section_text
hash vh1:16c6d8e040879d9b847cc9ce1e04351000dc9e323aee93dd10f68790541f39fb bit_operand
hash vh1:647ba8dadc8b1071f70e532e733f552ce9c942df34c1ce21be507c6d9336b005 labelled_record
hash vh1:3417318983314a22b87e08ea0c617a7fbfe37af22f4aed1a90a46bd972f4c147 labelled_text
hash vh1:93e44279ba64c311d57a9c5ef7e1fb0d8a309e7211e57021fccb9971bd4dba3a implied_field
