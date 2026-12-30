# voltaic interface 1.0 — generated, do not edit
edition 4.0
emit_arm : &mut Sink<'_> -> &Clause -> &str -> usize -> bool -> () @ out shared, clause shared, arm shared, indent shared, tail shared
ascribed_arm : &Pattern -> &str -> Option<String> ! none @ pattern shared, ty shared
sole_binder : &Pattern -> Option<String> ! none @ pattern shared
ascribed_list : &Expr -> &TypeExpr -> usize -> Option<String> ! none + mut depth + diverge @ inner shared, ty shared, indent owned
assert_call : &Expr -> usize -> String @ e shared, indent shared
emit_ladder : &[Guard] -> usize -> String @ rows shared, indent shared
emit_case : &Expr -> &[CaseArm] -> usize -> String ! diverge @ scrutinee shared, arms shared, indent shared
names_a_word : &str -> &str -> bool @ text shared, line shared
not_a_word_char : char -> bool @ c shared
arm_after_lets : &[String] -> &CaseArm -> usize -> String ! diverge @ lets shared, arm shared, indent shared
overlong : &str -> usize -> bool @ text shared, inner shared
catch_fallback : &Expr -> &Expr -> usize -> String @ subject shared, fallback shared, indent shared
emit_comprehension : &Expr -> &[Qualifier] -> Container -> usize -> String ! mut depth + diverge @ element owned, qualifiers owned, container shared, indent owned
emit_comprehension_into : &Expr -> &[Qualifier] -> &str -> usize -> String ! mut depth + diverge @ element owned, qualifiers shared, collected owned, indent owned
comprehension_loops : &[(&str, &Expr)] -> &[String] -> &Expr -> &str -> usize -> String ! mut depth + diverge @ draws shared, guards shared, element shared, collected shared, indent shared
emit_parallel : &Expr -> &[Qualifier] -> usize -> String ! mut depth + mut local + diverge @ element owned, qualifiers owned, indent owned
drawn : &Qualifier -> bool @ __vlt_a0 shared
condition_head : &str -> &Condition -> usize -> String @ keyword shared, condition shared, indent shared
breaks : &Condition -> bool @ condition shared
control_text : &Expr -> usize -> String ! diverge @ expr shared, indent shared
emit_block : &Option<String> -> &Block -> usize -> String ! diverge @ label shared, body shared, indent shared
emit_condition : &Condition -> usize -> String @ condition shared, indent shared
emit_operand : &ConditionOperand -> bool -> usize -> String @ operand shared, several shared, indent owned
loose_operand : &Expr -> bool @ e shared
emit_while : &mut Sink<'_> -> &Option<String> -> &Condition -> &[Stmt] -> usize -> () ! diverge @ out shared, label shared, condition shared, stmts shared, indent shared
bare_break : &Block -> bool @ block shared
negated : &Condition -> Option<Expr> ! none @ condition shared
loop_head : &Block -> Option<(Condition, &[Stmt])> ! none @ body shared
emit_control : &mut Sink<'_> -> &Expr -> usize -> bool -> () ! diverge @ out shared, expr shared, indent shared, tail shared
emit_control_inline : &mut Sink<'_> -> &Expr -> usize -> bool -> () ! diverge @ out shared, expr shared, indent shared, tail shared
emit_stmts : &mut Sink<'_> -> &[Stmt] -> usize -> bool -> () ! diverge @ out shared, stmts shared, indent shared, tail shared
emit_guards : &mut Sink<'_> -> &[Guard] -> usize -> bool -> bool -> () ! diverge @ out shared, guards shared, indent shared, tail shared, joinable shared
label_prefix : &Option<String> -> String @ label shared
one_line_if : &Condition -> &Block -> Option<&Block> -> usize -> Option<String> ! none @ condition shared, then_block shared, else_block shared, indent shared
emit_stmt : &mut Sink<'_> -> &Stmt -> usize -> bool -> () ! diverge @ out shared, stmt shared, indent shared, tail shared
try_block : &Block -> usize -> String ! diverge @ body shared, indent shared
two_armed : &[Guard] -> usize -> Option<String> ! none @ guards shared, indent shared
unlowerable : &str -> String @ what shared
emit_unsafe_block : &Block -> usize -> String ! diverge @ body shared, indent shared
MAX_WIDTH : usize
SINGLE_LINE_IF_ELSE_MAX_WIDTH : usize
hash vh1:482ab70677607af980e208c7d5a2d1d666e6aebf9aa2c65887b89bd6093c276c emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:66df0219b4294e1e095b63bdb8bada3a9bffa081cfcede468d1c787964d0426d ascribed_list
hash vh1:2b004a204c9287b565849423f28d2263747663b129db5ae141f73ef04a9ea234 assert_call
hash vh1:0697d435f8b2268fab8be7bc895d7fa01248347e3af840bbe3c9b30debfb9d1d emit_ladder
hash vh1:a3eaf6519e6fe17865b036f6f72b3e595d9e522fdbf3d471d170ee5a8f9905dd emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:d9cf2538c9c99e3d641caa9b97dd703e8b3763f5a7be1e58a4d8501005b2edab MAX_WIDTH
hash vh1:299ea32e273aadbded8801ade52fb79283ccc73be335c586d7621b8ad8f34319 catch_fallback
hash vh1:1fec58366eafbbdcea0f65dd050e6be60525a3281464aa53d2449d972d0b1e74 emit_comprehension
hash vh1:bfe32accf508da9bd312b6e549b648c2ac3ee34dd0eee4b1150718581cbb1d06 emit_comprehension_into
hash vh1:737c2f42f73797d52c67e8a2a0a8d36623d836c8cf136f82163537bde3804dff emit_parallel
hash vh1:73d41b6f993a2bbe93bb1c922137a7f9895c2adeca44ae7314b26f9559935ad4 condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:7609e004e9419964d8b7763740c20e790956303ab07615912e4d048a7ed7bcfc control_text
hash vh1:fb0bfec010e01bb01734da5e5c0cf9805403220cc09d6a559c87a57b7ebd9c8b emit_block
hash vh1:ec2d3e7a9e0c8992d13c8592b9b64c1a438416e2f448006e36745fcc793f4ed9 emit_condition
hash vh1:f0251b09ee3266424929b31957acc588d8a83fb7ea68edf11f1cd98140a7e9a7 emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:cefda5ee3d3f7b4448f72812cb8674070ee72e563e8b2cdd445870d7a69d3cb4 loop_head
hash vh1:3e1c460f22bd27be779615d4e6772204f10fadb8892a4a750db369b10d3c5919 emit_control
hash vh1:400090d5dcefae832d049021ff02d1f74d5b409adfee2fa418a48dba33b1b5f2 emit_control_inline
hash vh1:fde7e335e76d458c0a805bc5d87df56513b4d1155740d488c8038985cd97acf2 emit_stmts
hash vh1:4f96e4a71cfbee74b145f39390c9f015dec5b0caaf95d8e4afebf4efd301e365 emit_guards
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:b06c467d0306690104c750558e9dc9362a6bc8b33aaf3272816dc81f955181fb one_line_if
hash vh1:c80a5014cacde665304c8c742981466b12170e1950b632cfa853f244949a0367 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:576292e50d0aab4915de5f31a06d7934c29e0c3880ded80f4f1de530b8bc623e emit_stmt
hash vh1:d039ac4fc3e32e8ef9c5f2d8902146927ad89085c2e0ce7df537ee1af2982daf try_block
hash vh1:efd74baf8415b58ebe0a2ab9d775a2d792ce84a013691dc7df52dfced4531064 two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:367d390936d9431061a29ec0d6a91bdc5731009e75cd1d593c56fb0c2fc9d993 emit_unsafe_block
