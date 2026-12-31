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
hash vh1:e97fe9e1a1366df7c5d66c9359e3ffeda723ebb3d84bb6651690169032527ecd emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:17d01c1e0d46fee61d782cd104b80ce53662c6ba5b817bb70af076a5a9478940 ascribed_list
hash vh1:5c33b2e94cac85b4251ce8be29f32a6e1ec1d0611baa10ad3e437cab249501ac assert_call
hash vh1:33b216bfb88ad39841912609979b81eaafe99d461753a1e06cad68711cc23bb8 emit_ladder
hash vh1:fa49cf82ff7086bbba64122c7f0a6b1d1fa83a35d41550627bb333feb1a2c881 emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:d9cf2538c9c99e3d641caa9b97dd703e8b3763f5a7be1e58a4d8501005b2edab MAX_WIDTH
hash vh1:be47e6738e991d1fbe1f6d7bb66aef046de6be6729777b6bced61187cf1c784b catch_fallback
hash vh1:0bb2ae9c65e807464a43879c090d6437eb799cd25d162101b6a5d86ab9475c19 emit_comprehension
hash vh1:be7c47b1216f39e552234a857bfca12e8442c45a12369a6a5ef9d0a409b88381 emit_comprehension_into
hash vh1:79c289eddcf95653376178924e2c570c9e0ca9c1572ae7089c9a31c29d583746 emit_parallel
hash vh1:a029aa623eb5fbf6b2ca7b0e4f716cc648c7c3b4923b02ef8ddeb16b2f7d6942 condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:7a0fce309f822bb5b14782b9953ee730f89f4d03d3f2785060080d88ed88a60c control_text
hash vh1:b28c61c2d8d1f4c5bd42141a07a023d85a7123c05be66210c46389931dca9ebf emit_block
hash vh1:1d7cab2ae398cf8aa7f5dad70ef703149f23e635ac86f8c236c1241bafb896ee emit_condition
hash vh1:4240ca107f69eb03ddc7276838def5964d554993287fbde758c1492ccbb32780 emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:cefda5ee3d3f7b4448f72812cb8674070ee72e563e8b2cdd445870d7a69d3cb4 loop_head
hash vh1:b60fbc77e6a1a1e781cf951985cbd1a1828bcd2217c0e30aa80fa38615743e7e emit_control
hash vh1:43482893ad3dec54cf5b5ef116f7bc99762dbcda9c151881726d2ee56b6d115b emit_control_inline
hash vh1:f2dd30a8abc66b8e5d53691fe6b6294e2d577f2cd35102dba7506d2100bf4a86 emit_stmts
hash vh1:9f3c3a1fac315e4d7b51a73f5e84de74693efee4e2c0c62b94a43cd5b5888df8 emit_guards
hash vh1:3fc46d8ec858b3cc5b13a4542e0e9994367a9ef144396ecc6fde287bf8737496 emit_if
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:66fcccc31c514d1acbfcfec2ffbe2d6b6b251ab34eb1f1c666eb8875596d40df one_line_if
hash vh1:c80a5014cacde665304c8c742981466b12170e1950b632cfa853f244949a0367 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:f033af4c93ec6c41981775b855a1f8190528f6709f8ef1ea662166c7ce0f5f0d emit_stmt
hash vh1:4016d0f4b99f278ef912418b1d94044a850d6bd26d47320714c72d55c723f611 try_block
hash vh1:3458086bea9e207fd720907e6a4adcc07c7e83680d75dedf37ae61aebd2d1838 two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:bcd7fdda69c2310ad3f64a0465c655cb1826b1fee7a8a2824ae9a855f0114163 emit_unsafe_block
