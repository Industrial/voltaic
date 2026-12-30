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
hash vh1:e5dafa5b5cc511aed66abf34f376b9ed0b1c52b1bfe5dfa63626f44a95fd48fc emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:ba5ab18e5e640333e30668e031fe33ca03833b34e5a7c252798edd8265affa72 ascribed_list
hash vh1:14719b6f904923b5d98484c0bf2cdd90f07db87c220a2c6f4abe8324d319b86d assert_call
hash vh1:6cbecd3e30e994fb70686ab8ad5d79a44bf1542530115314b799deb56a0e60c6 emit_ladder
hash vh1:01e7e422e0f9500d125ddb0fe7b0f25b187f1931a25c4789ccedb4a34dfef3d3 emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:d9cf2538c9c99e3d641caa9b97dd703e8b3763f5a7be1e58a4d8501005b2edab MAX_WIDTH
hash vh1:3331f57a9a062d63cbbc7918da644640aa348ec87ed2aed4d23fc87f12d2a12b catch_fallback
hash vh1:de997801ba08c9e379cda49e7e9e948a20efcf00f276309fcc0cf1e32aa0a7e2 emit_comprehension
hash vh1:2d14cd3ce27a15f457456a41fa730cc7f309f3b77c434bdf1b20b758688c819c emit_comprehension_into
hash vh1:39ecca95b139e253da1d1b49aca767744168d50acc71763e7ff411087b3d38fb emit_parallel
hash vh1:93c793d6766b0dd279f78ee982f37d3cf1b0523d11bd8e5a10167166fb229720 condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:c0793525364d6ba76191e3bdf94e8a2d92b7376e1b034e873d6414ad5a6c8cc0 control_text
hash vh1:d20e7a1d66e73ef946514520e20e309814a5ddb89d902974c792c63862303f7c emit_block
hash vh1:58b7c9e3ffe0a4b9d0d7bf66e7dfdd20507f952dbd36cb7d1ca6d98b957a6501 emit_condition
hash vh1:55a220579184847d77474986ec103d06abf6cef8e698f8c16aa76273944fe498 emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:cefda5ee3d3f7b4448f72812cb8674070ee72e563e8b2cdd445870d7a69d3cb4 loop_head
hash vh1:ce7116e9255479417fd35c9e1245f8fd8ef63e185c91ab710e07320b2a3b475a emit_control
hash vh1:daf7a3e641a95100e70e6e69befc15b734a8a7e661ce7f3633b1964163a47f81 emit_control_inline
hash vh1:bea88240ce07b538429da40ef4b6eb817f14ae248653d886a29fa34db36ff518 emit_stmts
hash vh1:46c359574c3fff07b6bb59270b687cdbc5695d5e980c067fe5c507096547ba80 emit_guards
hash vh1:0a291179cc081f9b2164b7131f05b8e3f6931af05740e3ec58c3602f1a7548ad emit_if
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:e166f8925d44bc79955feb019150500391a37b48f19a3d172fb17bc281b2937f one_line_if
hash vh1:c80a5014cacde665304c8c742981466b12170e1950b632cfa853f244949a0367 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:98bff0ab5a155f671dcafc18003710a6ca0962d18f571aedd720af211d92d559 emit_stmt
hash vh1:829bee0bef5aa0afa4e8bab221ec77c5d07f87ac2a902b3a90c5ba676b2b402f try_block
hash vh1:c502529fda4b9550b32df504824be53b8e73d0a6dee68cc24820b4744e103bca two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:ac846a1784340add48f75bb988a8d4f819d007d42d7316ec9f50d0ec2e33bae0 emit_unsafe_block
