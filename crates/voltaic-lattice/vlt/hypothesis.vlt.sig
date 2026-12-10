# voltaic 2 signature sidecar — generated, do not edit
hypotheses : &FnDecl -> usize -> Vec<Predicate> ! mut top + mut whole @ declaration shared, at shared
admitted : &Expr -> Option<Predicate> ! none @ e shared
contains : Span -> usize -> bool @ span shared, at shared
holds : &Block -> usize -> bool @ block shared, at shared
source_of : &ConditionOperand -> &Expr @ operand shared
within : &Condition -> usize -> bool @ condition shared, at shared
in_block : &Block -> usize -> &mut Vec<Predicate> -> bool ! mut top + mut whole @ block shared, at owned, held owned
after_binding : &Expr -> &mut Vec<Predicate> -> () @ e shared, held shared
listed : &Expr -> Option<i64> ! none @ __vlt_a0 shared
after_exit : &Expr -> &mut Vec<Predicate> -> () ! mut whole @ e shared, held shared
leaves : &Block -> bool @ block shared
exits : &Expr -> bool @ __vlt_a0 shared
number : &str -> Option<i64> ! none @ text shared
matched : &Pattern -> &Term -> Option<Predicate> ! none + mut top @ pattern shared, subject shared
skip_arm : &CaseArm -> Option<&Term> -> &mut Vec<Predicate> -> () ! mut top + mut whole @ arm shared, subject shared, held shared
range_of : &str -> &Expr -> Option<Predicate> ! none + mut top @ binder shared, source shared
bounds_of : &str -> &Expr -> &Block -> &mut Vec<Predicate> -> () ! mut top @ binder shared, source shared, body shared, held shared
in_rows : &[Guard] -> usize -> &mut Vec<Predicate> -> bool ! mut top + mut whole @ rows shared, at owned, held owned
in_condition : &Condition -> usize -> &mut Vec<Predicate> -> bool ! mut top + mut whole @ condition shared, at owned, held owned
in_arm : &CaseArm -> usize -> &mut Vec<Predicate> -> bool ! mut top + mut whole @ arm shared, at owned, held owned
in_expr : &Expr -> usize -> &mut Vec<Predicate> -> bool ! mut top + mut whole @ e shared, at owned, held owned
assume : &Condition -> &mut Vec<Predicate> -> () @ condition shared, held shared
assume_operand : &ConditionOperand -> &mut Vec<Predicate> -> () @ operand shared, held shared
refute : &Condition -> &mut Vec<Predicate> -> () ! mut whole @ condition shared, held shared
conjuncts : &Expr -> &mut Vec<Predicate> -> () @ e shared, held shared
spread : Predicate -> &mut Vec<Predicate> -> () @ p shared, held shared
root_of : &str -> String @ mention shared
drop_names : &mut Vec<Predicate> -> &[String] -> () @ held shared, names shared
settle : &mut Vec<Predicate> -> bool -> &[String] -> () @ held shared, understood shared, names shared
forget : &mut Vec<Predicate> -> &Expr -> () @ held shared, e shared
forget_block : &mut Vec<Predicate> -> &Block -> () @ held shared, block shared
forget_condition : &mut Vec<Predicate> -> &Condition -> () @ held shared, condition shared
operands : &Expr -> Option<Vec<&Expr>> ! none @ e shared
interpolated : &[StrInterpPart] -> Vec<&Expr> @ parts shared
name_root : &Expr -> &mut Vec<String> -> () @ e shared, out shared
passed : &[Expr] -> &mut Vec<String> -> bool @ args shared, out shared
touch_block : &Block -> &mut Vec<String> -> bool @ block shared, out shared
touch_condition : &Condition -> &mut Vec<String> -> bool @ condition shared, out shared
touch_rows : &[Guard] -> &mut Vec<String> -> bool @ rows shared, out shared
touch : &Expr -> &mut Vec<String> -> bool @ e shared, out owned
