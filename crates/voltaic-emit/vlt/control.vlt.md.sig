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
hash vh1:f90aabbaefa6162a36a84b32513f4ddba082422c07b79fa24301e904d98adbc5 emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:6b475fa89c588c4e17a5833510bd215dc4bcb101003fc2abc55088fe93c261ad ascribed_list
hash vh1:f6b7d4ac182c91c3c83551f3f065aca278ae23423ed3a472508bfa25a47501ff assert_call
hash vh1:d0ca55a73a0e5511e616d18090deb94a57fd285b9aae98919fdf9aee614c26e5 emit_ladder
hash vh1:591b75137ce78a6e1412310b04c0922d17df007c527a67b99f0935a5270b6db0 emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:d9cf2538c9c99e3d641caa9b97dd703e8b3763f5a7be1e58a4d8501005b2edab MAX_WIDTH
hash vh1:fbc5899b913734aef8112c19825a07022dc2acba46de634d90df8762c8343cbc catch_fallback
hash vh1:753a6c838685ebc4a0fccff6e233c728d6157f1f23a15e166475560cf508d957 emit_comprehension
hash vh1:a92434e850841a7931c68d82c58564ec3e9cd0708033c413eb132360b1f91f2f emit_comprehension_into
hash vh1:d9df1bb1e34dddee642e230cfa06fa3e1fb7d968bb9f44f13f0ee3cc22042b1e emit_parallel
hash vh1:4358671365e7e92fb04b2d2489be454ae6f50eb11bd6e4cb69bc0d4d185d1251 condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:b72b065d1e01aac7d1d2294d3e3f482238d1d57065c2ab8e37d9abd23a1a2baa control_text
hash vh1:234b9ab357f19a6f58f3bf7c1a8508c856bdb5d8d3f8b757af52362d46577c32 emit_block
hash vh1:ad85b2d6cc4b1daab1c5030ab9ae4ac9815bceeb73b7a775c9833f0aa092cad8 emit_condition
hash vh1:6a04c41ec51880054a553bfecfd83f6fcb7f782356055631d7b682dc8f26cf32 emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:355bd551a015ba9e373e9101702fbd738b7de7ef57315e9ff4422b196330011e loop_head
hash vh1:ad8c9c1676ce0a86181911cd4639ee7d706ff394c4e65820fd8b0fa056300eff emit_control
hash vh1:e0a068c21436add2053af06a39cdd91f6641989b00f5a07b957e495d42037f1e emit_control_inline
hash vh1:9e8eabd6f3a7882ec5adb2ef27921f8cf986aa8c3be418b4083947d8c933bc07 emit_stmts
hash vh1:d8fa2f6e19995a2ed4617ea64f43679139ca46ac5dff25761572cae25b565002 emit_guards
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:606272eaf67237930ffa0a28f5f6f557e3d33c9a9d8a5bb9f3383de3fb5d3aa5 one_line_if
hash vh1:c80a5014cacde665304c8c742981466b12170e1950b632cfa853f244949a0367 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:394bc2b2a7cdb18ba54279a577dbc28d249d6624066539ad4d3e7237a863c31e emit_stmt
hash vh1:59e9ad9c30d13103dc00a496ca58bd58e2f7828e772edf136af7e72e2fd44883 try_block
hash vh1:a8258aee77b06f30b7ae941d434177dca97f251082e7cb77e7e0860764f28006 two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:1a964bd03a69a210f143807c34b1e5979fc916eab33c4d38f6e357f98dff5e85 emit_unsafe_block
