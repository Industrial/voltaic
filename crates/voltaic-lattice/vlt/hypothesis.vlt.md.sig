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
in_block : &Block -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> bool ! mut top + mut whole + diverge @ block shared, at shared, held shared, steady shared, checks shared, ensured shared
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
in_rows : &[Guard] -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> bool ! mut top + mut whole + diverge @ rows shared, at shared, held shared, steady shared, checks shared, ensured shared
in_condition : &Condition -> usize -> &mut Vec<Predicate> -> &[String] -> &[Checked] -> &[Ensured] -> bool ! mut top + mut whole + diverge @ condition shared, at shared, held shared, steady shared, checks shared, ensured shared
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
hash vh1:5e8a676a499288e4430cdad3e0b738054e98843bc036bbcd098306278555c882 hypotheses
hash vh1:cb8976559872e9ef4d2f2313c5b94d36c371b4478cd7466f48f22845f2c3c199 hypotheses_checked
hash vh1:5888219ba2a9cf95c4902b34c804329c81f64d1fb72b09ad1d4cd1377e3142ae hypotheses_known
hash vh1:1323ba840ca3a0d4bdf94b3d78988d614ac35547696d7db7ce4e9932b55244aa kinds
hash vh1:43725fde4371a158b9fda43dbafa4d26150343d6f65ed6cf4201fdb016f14d9b kinds_at
hash vh1:c6c2bbb9c0347d65ce80831a538f8c72d627ff0a64aec099321350e90f44cc4f ranges_at
hash vh1:05ed7fca8f9af06c1fecf6fa358b0dedc35b1bb8e9ab9ef66d2db196c0275266 steady_names
hash vh1:9434ffd8d10c9d28cf5995ae6a27bf094e5757e07a6740da49ed98f6140376b7 admitted
hash vh1:b80e5334669738a351284848c777b5878010c3303e93c12562a0144e3ead57dc is_constructor
