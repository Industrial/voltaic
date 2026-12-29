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
hash vh1:7038caa2a0ffc4d9a1d27043ec40ab75a55330cb451c4499b2caf17b234c7ba9 emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:d72580982ec2c0c1263a5f97e09be51c88abba387dd4628f7095704b756746c5 ascribed_list
hash vh1:144ca851f445f6fa020f573f1ab6fe92d60965a41250e92620c50832fcf142d6 assert_call
hash vh1:e6d63bd0a438f07ee879f89bdfc3427779420b71b19fb862322e20fcd040140f emit_ladder
hash vh1:91a9eaa0bb30019689819dfbd50a83c98f9c7bcd46f47d71839d951417413614 emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:d9cf2538c9c99e3d641caa9b97dd703e8b3763f5a7be1e58a4d8501005b2edab MAX_WIDTH
hash vh1:85a1663a1e3c67d2763daabf627b4e6af509363c5b0981b3bc92bf0444dc5cb0 catch_fallback
hash vh1:52991e44340fad33304572de63ff7ff07387d18a6647073b9b9671c66bd0e2d4 emit_comprehension
hash vh1:475046b200253a7ec549fabd64003ed9d07681f576e4dee8597b0c8b8ba4dbdc emit_comprehension_into
hash vh1:6bd9908b0e03779a6894d9e5d558eb38b0945263650ddbae615787d4032db439 emit_parallel
hash vh1:3b7b24061a8424766ca653d6eb9d1c93f1e468212b50ef0a598426360d54ba97 condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:8b4a105c091deb5fc7331076c948252e51c8ed68d91f4f68ab2603987c2b0aef control_text
hash vh1:37d9556a9a4e1ac8f8fdecc86e5f8e8eee68628fdfd36e3118f1f4638a88891a emit_block
hash vh1:097729661867679f4cf96e8efccd54aec1aeda8af46541472dd296d6c6341b58 emit_condition
hash vh1:a323cfa780e212a70fdfc54a96f2372a0f1f9968c4f94491bad01c0b2fafccf3 emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:355bd551a015ba9e373e9101702fbd738b7de7ef57315e9ff4422b196330011e loop_head
hash vh1:efc129de4b008b0acff58a8af0f972de8e40474d2e9174c4e53c8a1cd84a8c51 emit_control
hash vh1:e4cd4ecf50eee76422b6dfea83374c7d3bce823246e86af0f36f5a7b9bd0b229 emit_control_inline
hash vh1:ea11c84a49f88598a53179c17cc4fc8bc4ce148ef52b688f21efaf290b21c0de emit_stmts
hash vh1:b09b72da76344be99f6fdb88175e7b61114ed6c4c3b5809c6e50ddb84fe704c0 emit_guards
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:5321ae989f2c28735396f08713803e82d0403008a8b2da7cb5cda8f3676e9f94 one_line_if
hash vh1:c80a5014cacde665304c8c742981466b12170e1950b632cfa853f244949a0367 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:5d9ed2549ec6507625295b00f22253cc8453fcaf0c8c0b4e1c5a54271dd5e37a emit_stmt
hash vh1:0573b88276b33e96e046f231036471163f35d642bcaeb27b40dd4effbd7de4e2 try_block
hash vh1:dcb8eb8fdc0625fec2066c6a00ed2d53b827aecb6a532fc992f7ba420d2a0b92 two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:f6b6df503b4770dc64a83bdff0da7a81a03d04e5c52f7dd05a21306ecb09ba40 emit_unsafe_block
