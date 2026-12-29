# voltaic interface 1.0 — generated, do not edit
edition 4.0
hypotheses : &FnDecl -> usize -> Vec<Predicate> ! mut body + mut top + mut understood + mut whole + diverge @ declaration shared, at shared
hypotheses_checked : &FnDecl -> usize -> &[Checked] -> Vec<Predicate> ! mut body + mut top + mut understood + mut whole + diverge @ declaration shared, at shared, checks shared
hypotheses_known : &FnDecl -> usize -> &[Checked] -> &[Ensured] -> Vec<Predicate> ! mut body + mut top + mut understood + mut whole + diverge @ declaration shared, at shared, checks shared, ensured shared
kinds : &FnDecl -> &Clause -> Vec<(String, String)> @ declaration shared, clause shared
clause_at : &FnDecl -> usize -> Option<&Clause> ! none @ declaration shared, at shared
kinds_at : &FnDecl -> usize -> &[Checked] -> Vec<(String, String)> ! mut body + mut understood + diverge @ declaration shared, at shared, checks shared
ranges_at : &FnDecl -> usize -> &[Checked] -> Vec<Predicate> ! mut body + mut understood + diverge @ declaration shared, at shared, checks shared
collection : &str -> bool @ text shared
sequence : &str -> bool @ text shared
steady_names : &FnDecl -> &Clause -> &[Checked] -> Vec<String> ! mut body + mut understood + diverge @ declaration owned, clause owned, checks owned
ranged_of : &[Checked] -> &str -> Option<&Checked> ! none @ checks shared, written shared
steady_in : &FnDecl -> &Clause -> &[Checked] -> Vec<String> ! mut body + mut understood + diverge @ declaration shared, clause shared, checks shared
unchanging : &str -> bool ! mut body @ text shared
kept : &Expr -> &[String] -> bool @ e shared, steady owned
admitted : &Expr -> Option<Predicate> ! none @ e shared
contains : Span -> usize -> bool @ span shared, at shared
holds : &Block -> usize -> bool @ block shared, at shared
source_of : &ConditionOperand -> &Expr @ operand shared
within : &Condition -> usize -> bool @ condition shared, at shared
in_block : &Block -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> bool ! mut top + mut whole + diverge @ block shared, at owned, held owned, steady owned, checks owned, ensured owned
after_check : &Expr -> &mut Vec<Predicate> -> &[Checked] -> () @ e shared, held shared, checks shared
vouched : &Pattern -> &Expr -> &[Checked] -> Option<Predicate> ! none @ pattern shared, source shared, checks shared
constructed : &Pattern -> &Expr -> Option<Predicate> ! none @ pattern shared, source shared
field_term : &Pattern -> &str -> usize -> Term @ pattern shared, root shared, index shared
sole_name : &Term -> Option<String> ! none @ term shared
is_constructor : &str -> bool @ name shared
called : &Expr -> Option<String> ! none @ e shared
after_binding : &Expr -> &mut Vec<Predicate> -> &[Ensured] -> () @ e shared, held shared, ensured shared
promised : &Expr -> &str -> &[Ensured] -> Option<Predicate> ! none @ value shared, binder shared, ensured shared
built : &Expr -> Option<Term> ! none @ value shared
listed : &Expr -> Option<i64> ! none @ __vlt_a0 shared
after_exit : &Expr -> &mut Vec<Predicate> -> &[String] -> () ! mut whole + diverge @ e shared, held shared, steady shared
leaves : &Block -> bool @ block shared
exits : &Expr -> bool @ __vlt_a0 shared
number : &str -> Option<i64> ! none @ text shared
matched : &Pattern -> &Term -> Option<Predicate> ! none + mut top @ pattern shared, subject shared
skip_arm : &CaseArm -> Option<&Term> -> &mut Vec<Predicate> -> &[String] -> () ! mut top + mut whole + diverge @ arm shared, subject shared, held shared, steady shared
nullary : &Pattern -> &Term -> Option<Predicate> ! none @ pattern shared, subject shared
range_of : &str -> &Expr -> Option<Predicate> ! none + mut top @ binder shared, source shared
counted : &str -> &Expr -> &Block -> &[String] -> Vec<String> ! mut top + diverge @ binder shared, source shared, body shared, steady shared
bounds_of : &str -> &Expr -> &Block -> &mut Vec<Predicate> -> &[String] -> () ! mut top + diverge @ binder shared, source shared, body shared, held shared, steady shared
in_rows : &[Guard] -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> bool ! mut top + mut whole + diverge @ rows shared, at owned, held owned, steady owned, checks owned, ensured owned
in_condition : &Condition -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> bool ! mut top + mut whole + diverge @ condition shared, at owned, held owned, steady owned, checks owned, ensured owned
in_arm : &CaseArm -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> Option<Predicate> -> bool ! mut top + mut whole + diverge @ arm shared, at owned, held owned, steady owned, checks owned, ensured owned, granted shared
in_expr : &Expr -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> bool ! mut top + mut whole + diverge @ e shared, at owned, held owned, steady owned, checks owned, ensured owned
assume : &Condition -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> () ! diverge @ condition shared, held shared, steady shared, checks shared
assume_operand : &ConditionOperand -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> () ! diverge @ operand shared, held shared, steady shared, checks shared
refute : &Condition -> &mut Vec<Predicate> -> &[String] -> () ! mut whole + diverge @ condition shared, held shared, steady shared
conjuncts : &Expr -> &mut Vec<Predicate> -> () @ e shared, held shared
spread : Predicate -> &mut Vec<Predicate> -> () @ p shared, held shared
root_of : &str -> String @ mention shared
drop_names : &mut Vec<Predicate> -> &[String] -> () @ held shared, names shared
settle : &mut Vec<Predicate> -> bool -> &[String] -> () @ held shared, understood shared, names shared
forget : &mut Vec<Predicate> -> &Expr -> &[String] -> () ! diverge @ held shared, e shared, steady shared
forget_block : &mut Vec<Predicate> -> &Block -> &[String] -> () ! diverge @ held shared, block shared, steady shared
forget_condition : &mut Vec<Predicate> -> &Condition -> &[String] -> () ! diverge @ held shared, condition shared, steady shared
operands : &Expr -> Option<Vec<&Expr>> ! none @ e shared
interpolated : &[StrInterpPart] -> Vec<&Expr> @ parts shared
name_root : &Expr -> &mut Vec<String> -> () @ e shared, out shared
passed : &[Expr] -> &mut Vec<String> -> &[String] -> bool ! diverge @ args shared, out shared, steady shared
touch_block : &Block -> &mut Vec<String> -> &[String] -> bool ! diverge @ block shared, out shared, steady shared
touch_condition : &Condition -> &mut Vec<String> -> &[String] -> bool ! diverge @ condition shared, out shared, steady shared
touch_rows : &[Guard] -> &mut Vec<String> -> &[String] -> bool ! diverge @ rows shared, out shared, steady shared
touch : &Expr -> &mut Vec<String> -> &[String] -> bool ! diverge @ e shared, out owned, steady owned
hash vh1:36982a0dd8dab113047b2cc8752370a6e131b28e5e1de40410deedbc2cb9a95a hypotheses
hash vh1:4f4f27a369ca127743c1411bb3b36e02a1c29b62365e0739a65ea00f784ea7f7 hypotheses_checked
hash vh1:54702a4d7d71400991af982e674493d109aac4d12107643517187bfa3aa57f04 hypotheses_known
hash vh1:1323ba840ca3a0d4bdf94b3d78988d614ac35547696d7db7ce4e9932b55244aa kinds
hash vh1:db753bb768b7eb5b4fc26dd9c9009add70a5994009450bae1f4f650cfe4a85e9 kinds_at
hash vh1:e5908e5e15edbd6aac1cfbb6378ff9888791047f4f7e4e4bb336b1f3b54f9f33 ranges_at
hash vh1:011b6214449861356bb667c7dd09530028d69c752bf1708a93c018d77ec2a59f steady_names
hash vh1:afaf5f09f78cbb676539c0d9ccb9a54d0db8d362672fbc4e5f93b56bd253e37d admitted
hash vh1:b80e5334669738a351284848c777b5878010c3303e93c12562a0144e3ead57dc is_constructor
