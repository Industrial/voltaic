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
hash vh1:ec963b325da441856208c2255451c4f5ae8cbbb94c148a094c995927e085bdb6 emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:94d0c56a6ae47dbec6cef28e9ce813265c52d803aa0069eb76db07929d8bf74c ascribed_list
hash vh1:9f37955ec1efd5f19df619950f7c9a608381446ae5996073771dbbc0ad57e652 assert_call
hash vh1:c771ede4b40c71c59944c330a9d73e43482a723d0e775cc70bbf8a6d9bf98ce6 emit_ladder
hash vh1:3c241a84c63c6d0ce9feb8cf498c22cfa66ab4e78edb1fb4f395dd32cea05fb5 emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:d9cf2538c9c99e3d641caa9b97dd703e8b3763f5a7be1e58a4d8501005b2edab MAX_WIDTH
hash vh1:6d200d5eb3fcd949412fe369207f4180a2004c607878d63902b01b27a00ed8e8 catch_fallback
hash vh1:e1c6b0f6d7e8598fe015822a99ea672a9b8f3cd2850f4cf990ed6ce4a59b8d9c emit_comprehension
hash vh1:dcc26eac56c5ea8e5f087d60db225951e5028ebd6f9d742693c902fdc6ca000d emit_comprehension_into
hash vh1:da4e8d81cfa80d02f6de69419b5386edbb965733267743de69b95ac562c5383a emit_parallel
hash vh1:ca22fee5910a3b50eb179120cc59c60e2d05d10aacb286284c57e54bdf798b07 condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:ed426f00aa07cf9d89df9dc1a9231de1c276c7983f4769285c812728d924263b control_text
hash vh1:49095cd1e40664b0ad75960ba2a804fe366bbe7b54e6fbd290c1cca9ab79fd03 emit_block
hash vh1:4ad678ee07f5cef074ebc7eced4d8e153162b1983f00bf12a6738360eefbf6fe emit_condition
hash vh1:a81e21c8746d3bcf8cb4d9e528b067c9d16dd018f3a79708efa2cb5fbca39758 emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:cefda5ee3d3f7b4448f72812cb8674070ee72e563e8b2cdd445870d7a69d3cb4 loop_head
hash vh1:f4b73015735ad1a16e00e8a62b4bf400152287886da51ff88b6aa54e6a3878e1 emit_control
hash vh1:0b1530f46da217a7e70688a1b77934cfb033cc6ed62ea0a992f4c10a6beeaa37 emit_control_inline
hash vh1:3f941b351f75f8578761c45dd2d95a6b0b16ca3834534483659dc8c96a92b62f emit_stmts
hash vh1:b71876625477e5820f54636d166c4c86cc482779ca8c22cb16bfcbf44725c4aa emit_guards
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:c94d5b51f23de380ac85ff6d1f89b25240cfd62ceb85cb757a539036bdabb5fe one_line_if
hash vh1:c80a5014cacde665304c8c742981466b12170e1950b632cfa853f244949a0367 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:eaf93549cd4b93f11ffd081ccb8c83bcd061cd0cc41d51b63536cc906b8dddd1 emit_stmt
hash vh1:1099682920b47b6585d09ea7ed300ecea300863a45fd34118014395b9f1cb2ac try_block
hash vh1:8adee34b09695780d54b0bfcf8fa27b61976de2b5985f3a82e7d17d126cc566c two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:2e70557e9fba5fad1d32a07e8f57c66d3a556d15c8acddebd551f9c4952b164a emit_unsafe_block
