# voltaic 2 signature sidecar — generated, do not edit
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
