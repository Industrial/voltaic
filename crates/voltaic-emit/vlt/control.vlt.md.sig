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
hash vh1:58d1af15c64e6b81e448cab17b36b7be20c4f02e047461b5a4cb9029b59cfdce emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:eb3d121ee025b036d787cb571ea62e1c53756cf2e67e98a6a052876fcbf7b9fc ascribed_list
hash vh1:74ccbd91061481abcd7d66f70adc1dcceb1ee4f049df630a917c92ebe33eb7fd assert_call
hash vh1:3b66efd426ab80387efbe5f434ac3be8d333cbe51a08cd0cf861ac32c53fb8b6 emit_ladder
hash vh1:9f7d9a8634f1156e78b4a8673199e3682d4fef7549093d94e4031a9f1833240d emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:d9cf2538c9c99e3d641caa9b97dd703e8b3763f5a7be1e58a4d8501005b2edab MAX_WIDTH
hash vh1:ee9f5d0e3273ac2fee5f39a99cb7a91757a0171269dcb721784261cb0c9c6873 catch_fallback
hash vh1:977982daddc2bd5b61cc515bc2325d4e2449e69d61420f76d6933c4225605368 emit_comprehension
hash vh1:2e3ebcb5d64c7eb7ccd20db6195249e3cf52ad5fbc968176ffa67ca9375b34e7 emit_comprehension_into
hash vh1:758759d4e5458817e6a28e7f84b08e2c25785a08871bb149745ce78123b0efdc emit_parallel
hash vh1:84c0a662401f4ba64f5bae53f72ae1d6ce937ce6eb5044bfb841239e6dd834ec condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:1193519f1975b23b72f6c36b0ac651f6cc382a68f8a318d5f2520410ebf31495 control_text
hash vh1:1f2ce61d609e72292a2ce62af29ad98a816e10d78546d6dabda2aaec15b9839c emit_block
hash vh1:9c17169695ba99fdeb228ec2fe8285182fd0e6d07b7e299ef4e7bb76955b60bf emit_condition
hash vh1:4f34244e8a9424879ab3a42a6a13dce7d1b87c783e4dd78dd7b647fbb3565e3f emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:355bd551a015ba9e373e9101702fbd738b7de7ef57315e9ff4422b196330011e loop_head
hash vh1:58c8208efc8ce6be39edf760c9a7c43c3df5d17f8c2e34bc8a6518520043b830 emit_control
hash vh1:ba8c1ef05f7dd5d1eccfbac5ff5ad76eac595fcc796c6b45b4ef670c4ebf0711 emit_control_inline
hash vh1:76acdc04caef80c99580997940db1eba1aa0c70c31c1612ea7c5fc62be9300fa emit_stmts
hash vh1:4bd9579a0eeb2c2a8bc4727666ebd7d982ebe30c4e0d1d56d5bbfe7a823f7e0a emit_guards
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:b0361578ab9024e6e5e933613de666e95b5dbf4dc70fa0001741cabefd2a8bd7 one_line_if
hash vh1:c80a5014cacde665304c8c742981466b12170e1950b632cfa853f244949a0367 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:dc9c798cbae833bf575bef9986835a7a4ad7c4f7e14b898c1d02482492240143 emit_stmt
hash vh1:0ca1346cb7ba49bc7f77076f6feab336d4179879f539a4ff5e6494f3335188e4 try_block
hash vh1:ea6bf07e45cc3419f679ef50e700baa876b91f55d66d4ac80523cd311d2ba2b5 two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:db769b3c16a85c273d0e5d5116d5b9b137907b6dbfeda052934850ebb1282d23 emit_unsafe_block
