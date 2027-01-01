# voltaic interface 1.0 — generated, do not edit
edition 4.0
emit_arm : &mut Sink<'_> -> &Clause -> &str -> usize -> bool -> () @ out shared, clause shared, arm shared, indent shared, tail shared
ascribed_arm : &Pattern -> &str -> Option<String> ! none @ pattern shared, ty shared
sole_binder : &Pattern -> Option<String> ! none @ pattern shared
ascribed_list : &Expr -> &TypeExpr -> usize -> Option<String> ! none + mut depth + diverge @ inner shared, ty shared, indent owned
assert_call : &Expr -> usize -> String @ e shared, indent shared
emit_ladder : &[Guard] -> usize -> String @ rows shared, indent shared
emit_case : &Expr -> &[CaseArm] -> usize -> String ! diverge @ scrutinee shared, arms shared, indent shared
arm_body : &Expr -> usize -> String ! diverge @ body owned, indent owned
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
emit_if : &mut Sink<'_> -> &Condition -> &Block -> Option<&Block> -> usize -> bool -> bool -> () ! diverge @ out shared, condition shared, then_block shared, fallback shared, indent shared, tail shared, single shared
label_prefix : &Option<String> -> String @ label shared
one_line_if : &Condition -> &Block -> Option<&Block> -> usize -> Option<String> ! none @ condition shared, then_block shared, else_block shared, indent shared
emit_stmt : &mut Sink<'_> -> &Stmt -> usize -> bool -> () ! diverge @ out shared, stmt shared, indent shared, tail shared
try_block : &Block -> usize -> String ! diverge @ body shared, indent shared
two_armed : &[Guard] -> usize -> Option<String> ! none @ guards shared, indent shared
unlowerable : &str -> String @ what shared
emit_unsafe_block : &Block -> usize -> String ! diverge @ body shared, indent shared
MAX_WIDTH : usize
SINGLE_LINE_IF_ELSE_MAX_WIDTH : usize
hash vh1:7098dcefe05db981588636404a576f51733b240e44af8545866fe38bfc314c0b emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:e0e55df1f3a5073787ecce0cc86dcc19866bbe96a2cc39de2e9b577a058f655a ascribed_list
hash vh1:de8717985b1cc8a896b7d775f34d1d98f3f7e5e341d92331db5c461ce424a2b2 assert_call
hash vh1:7e6dbec04e5b192cd440bf95496612a8a0882b17ceb3d8586f7f8393dbf623f7 emit_ladder
hash vh1:1ee85245e6155d69b677ca9e710ba3425e7bbfe60e7764f2c97d3b8a365a3939 emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:9c876af88565b94969512e8362800ce97c1a29967f5aa7b5b5549df62009db49 MAX_WIDTH
hash vh1:d258d7514ccb5db217e786cbed56b094d0e126a2c3dd462e9d8a049b858fee2f catch_fallback
hash vh1:68a20a797928ad5cce337f50f860e1fec276dfdeeafda440b78df496b4f2ceb8 emit_comprehension
hash vh1:7bff64f1f1ee3138e55a9606e6936c54e2df9ebbef7fc1cc9299baa6155338ac emit_comprehension_into
hash vh1:e79d7ec72eb079b5826d78214eeb7d6532e9b0d989381b384c4162b6cc8a3a4f emit_parallel
hash vh1:4f93d0a3c9c9e02c9a54f10b163a9b1f2cc18440912c903a8774fb13c6a77f03 condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:84210e34f39bd780b9815c00353e3a4bddf683b5cd414a01495a4bd860092593 control_text
hash vh1:a2f67dd658baae8e984b5bc54814869b5e0b8c057815ba6d923e18fe7dfcf271 emit_block
hash vh1:743f6fbc24e6936b4a1539d119b3d0be4385a509dfa3d7884cae4941f101aeed emit_condition
hash vh1:b2481f8dddcfe4a934a58bdfcd52f94c417330c71844bfad928cc6c2633388e3 emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:cefda5ee3d3f7b4448f72812cb8674070ee72e563e8b2cdd445870d7a69d3cb4 loop_head
hash vh1:38aeed3596b853cda5344275d85098a772e9b6ef1b09d018d4639226fb301d23 emit_control
hash vh1:534b7b7f8fb658294542ba6974b127497d200463b8745a1bed4d57a1aa10bdb0 emit_control_inline
hash vh1:60cd8937a7c3ad17601fb32b2c65b422b8775ea5729a9a7bf5958a386af55374 emit_stmts
hash vh1:6c854e03e4908cd673f60683fb45833d01dfd517468035fa7a23880d5cfaeba1 emit_guards
hash vh1:c6c7ff711b05c6bb67ec07ba07c7ec4e01c654a3bacf8a77da7d7bb46ecaeb96 emit_if
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:6d9f59ce233862006d0a6152aa839d1eabcde2b3aea97277a1f831bfe40a1dbe one_line_if
hash vh1:5ac349e932d5d0c295479eddbff58d4064425018c1f1bbf5241b1be8cd06a9b6 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:8d8406c926149cc80929e6de5ac08767f4e7727f400d916335e05869b56a358b emit_stmt
hash vh1:b4d3525ef52e478c0ac980a253156c756d4674bccbf76bf7d017861e3e65af88 try_block
hash vh1:1c7fa18b79d318f3ddf4a1423780580372c61e48faf0cde84aa2bb247e917bbe two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:797e20ee20b88f68105b54c4c4212a4e36f9c31acc97472c8fe631d46ec6c227 emit_unsafe_block
