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
hash vh1:f6bb6bf684492456d23bbafd36e55102d6427a829f3067c554afa1799c0b0ed7 emit_arm
hash vh1:a28e4af45c1eb18993b889c1d774e28c13c99b7a3a072835f21273a1f2394116 ascribed_arm
hash vh1:5b8ff0e45623578ca037f37627412d2c1c7bfb2323cde5af0ac4d0a89e392961 sole_binder
hash vh1:ba5efc7a30ba3232217a97e28a98684d5e66af74fde4cbc24e95dfe05158ca37 ascribed_list
hash vh1:de03b5ca46c49c357e5f4a47e794e4bfd54cf9fc40d9b06f4b1736384c619d65 assert_call
hash vh1:a0dd4d82471609d33c84ec441e97a9a251abf0ffebb4df2800f5d836dfd3d6e6 emit_ladder
hash vh1:6c6fae37ee9793ce62931ca4cb209430c2262769f00431253a5acbe3e262ba72 emit_case
hash vh1:15626f4883df88b04c47e56301abaf11a1acf6464d445e23be2ddf6d9fb727d5 not_a_word_char
hash vh1:9c876af88565b94969512e8362800ce97c1a29967f5aa7b5b5549df62009db49 MAX_WIDTH
hash vh1:09f7124d5440e4483d49d1862d2a93f0973dc31af3497f84a501a0aa18460ba4 catch_fallback
hash vh1:3b880ab4841959a2f1d9c10ce3e365bb8a66354207e8c0c30336fc53be6a3562 emit_comprehension
hash vh1:779b2a6abae7c591ecb1dfae35461023f9332df4237754a686c80d1c42ffab19 emit_comprehension_into
hash vh1:99c11eed1e3d08b02874a7a05d414c7e03aa30125b45c9bc222e4dbad763d085 emit_parallel
hash vh1:5d53d97747bffd1869eb25d4e70969c37ba48fdd71bfdb6ca32386f673785fff condition_head
hash vh1:6f615ed9dd4a62e3bc27db565b202956d0cffea1c0b50ef19605a5f23dc2cb4e breaks
hash vh1:15908df6cadc42e2e308719ad68e87ec18f9db6048922cddd74adef04758d039 control_text
hash vh1:e629e502747c337607e4833941a4571bc1c990afc82be3b8863e4f673a769c12 emit_block
hash vh1:44f8b0765e926d3d7176b946334eb5d39e4d236160f320627ae172174ed3abfc emit_condition
hash vh1:e6df79e8b5b4dc8870e309a5442cee905378df0f85e39845e79ca0da17fb1dea emit_while
hash vh1:30e464b99fd868999972bfd0675414cf6e4d06a8102280f44d183c2a62415f44 bare_break
hash vh1:d03f4b4bdcb66d05532dc9d34d7af5db2b7d0c0bcac7e9cb0e1bf9c570efc31a negated
hash vh1:cefda5ee3d3f7b4448f72812cb8674070ee72e563e8b2cdd445870d7a69d3cb4 loop_head
hash vh1:91e36bcb5eb185ca37606c668f2432872974c898b5f2d142e4c4e3a834ee58c9 emit_control
hash vh1:2eaed0a4c082092c26b49f2f82bf08c8e648212f104708af552bc606009bb7b2 emit_control_inline
hash vh1:87f4cdc4b490b638f17c553cfd44477f172aecb17998c65687686fd3ee2d51cd emit_stmts
hash vh1:75a1bb259e02e874d061f13be18a3a3a014deb53410e8b318a29a3076391d5cf emit_guards
hash vh1:a741226c83f2eb83ab5f60479c268bf77f5b2e75ed720d7bb730538ca2a81537 emit_if
hash vh1:7cd4a9a51d82817bd841ebdf5d9c659bbd40d9638ceac9f9ae84e38af117f87e label_prefix
hash vh1:f52b79a979dcbc48c7767e1451f5e452a8d6127c4bd447837ad2dc5b20e694b5 one_line_if
hash vh1:5ac349e932d5d0c295479eddbff58d4064425018c1f1bbf5241b1be8cd06a9b6 SINGLE_LINE_IF_ELSE_MAX_WIDTH
hash vh1:aac0b3b637aa07fe88158058a10bc875c90a5d53ee486c80b11482e3b8acc4f9 emit_stmt
hash vh1:f84a9645ab2f71ac77b1e9e74be2210c30e6813a2fe3472f343d690850e70cc0 try_block
hash vh1:d9085f1d2b3b2fb7d86709b26af41cb9abbbb4ce713178237d1603b20e8ffede two_armed
hash vh1:7c650a4d2a392421b894d0d3ee870c4123bf97b5a73f7caa611d32cefe635a2c unlowerable
hash vh1:168665db27be984f09a3c2555438d3a84db16de9f25a42f326e784035d2efb9c emit_unsafe_block
