# voltaic interface 1.0 — generated, do not edit
edition 4.0
PRIMITIVES : &[&str]
infer_const_fns : &mut Program -> &[Inferred] -> () ! mut f + mut grew + diverge @ program shared, definitions shared
const_shaped : &voltaic_ast::FnDecl -> &[Inferred] -> bool @ f shared, definitions shared
primitive : &TypeExpr -> bool @ ty shared
const_clauses : &voltaic_ast::FnDecl -> &[String] -> bool ! diverge @ f shared, chosen owned
const_body : &voltaic_ast::ClauseBody -> &[String] -> bool ! diverge @ __vlt_a0 shared, chosen owned
const_guard : &voltaic_ast::Guard -> &[String] -> bool ! diverge @ row shared, chosen shared
const_condition : &Condition -> &[String] -> bool ! diverge @ cond shared, chosen shared
const_operand : &voltaic_ast::ConditionOperand -> &[String] -> bool ! diverge @ __vlt_a0 shared, chosen owned
const_pattern : &Pattern -> bool ! diverge @ p shared
const_arm : &voltaic_ast::CaseArm -> &[String] -> bool ! diverge @ arm shared, chosen shared
const_block : &Block -> &[String] -> bool ! diverge @ block shared, chosen shared
const_expr : &Expr -> &[String] -> bool ! diverge @ e shared, chosen owned
const_callee : &Expr -> &[String] -> bool @ __vlt_a0 shared, chosen shared
const_operator : &BinaryOp -> bool @ op owned
lower : &mut Program -> &[Inferred] -> Vec<Unresolved> ! mut body + mut c + mut total + diverge @ program shared, definitions shared
VALUE_HELP : &str
INTERIOR_HELP : &str
INTERIOR : &[&str]
inferred_values : &[Item] -> Vec<(Span, String, String)> @ items shared
as_value : Unresolved -> &[(Span, String, String)] -> Option<Unresolved> ! none @ refusal owned, values shared
interior_mutable : &Program -> &[(Span, String, String)] -> Vec<Unresolved> ! diverge @ program shared, values shared
holds_interior : &Program -> &str -> usize -> bool ! diverge @ program shared, ty shared, depth shared
data_fields : &Program -> &str -> Vec<String> @ program shared, name shared
field_types : &voltaic_ast::DataDecl -> Vec<String> @ d shared
gather : &[Item] -> &mut Vec<String> -> &mut Vec<String> -> &mut Vec<String> -> () ! diverge @ items shared, plain shared, members shared, traits shared
member_names : &[ClassMember] -> bool -> Vec<String> @ members shared, only_plain shared
lower_items : &Plan -> &mut [Item] -> () ! mut body + mut c + mut total + diverge @ plan shared, items shared
lower_const : &Plan -> &mut ConstDecl -> () ! mut body + mut c + mut total + diverge @ plan shared, c shared
lower_top : &Plan -> &mut ConstDecl -> () ! mut body + mut c + mut total + diverge @ plan shared, c unique
lower_site : &mut Expr -> &Plan -> () ! mut ? + diverge @ e shared, plan shared
draw_loop : &Plan -> &Ident -> &Expr -> Vec<Expr> -> Span -> Vec<Expr> ! diverge @ plan shared, binder shared, source shared, inner shared, at owned
check_site : &mut Expr -> &Plan -> () ! diverge @ e shared, plan shared
check_macro : &Plan -> &str -> Span -> () @ plan shared, name shared, at shared
check_method : &Plan -> &str -> Span -> () @ plan shared, name shared, at shared
check_callee : &Plan -> &Expr -> Span -> () @ plan shared, callee shared, at shared
check_path : &Plan -> &str -> Span -> () @ plan shared, text shared, at shared
check_type : &Plan -> &TypeExpr -> () @ plan shared, ty shared
check_target : &Plan -> &Expr -> Span -> () ! diverge @ plan shared, target shared, at shared
comprehension_reason : bool -> &Container -> &[Qualifier] -> String @ parallel shared, container shared, qualifiers shared
blocked : &Plan -> &str -> Option<String> ! none @ plan shared, name shared
refuse : &Plan -> Span -> String -> () @ plan shared, span owned, shown owned
is_guard : &Qualifier -> bool @ __vlt_a0 shared
draws_a_name : &Qualifier -> bool @ __vlt_a0 shared
destructures : &Qualifier -> bool @ q shared
is_word : char -> bool @ ch shared
heap_in : &str -> Option<String> ! none @ text shared
last_segment : &str -> &str @ text owned
root_name : &Expr -> Option<String> ! none + diverge @ __vlt_a0 shared
array_type : &str -> Option<(String, String)> ! none @ text shared
zero_of : &str -> Span -> Option<Expr> ! none @ element shared, at owned
literal : &str -> Option<u128> ! none @ text shared
literal_count : &[Qualifier] -> Option<u128> ! none + mut total + diverge @ qualifiers shared
draws : &Expr -> Option<u128> ! none + diverge @ source shared
number : &Expr -> Option<u128> ! none @ __vlt_a0 shared
unparen : &Expr -> &Expr ! diverge @ e owned
fresh : &Plan -> usize @ plan shared
name : &str -> Span -> Ident @ text shared, at owned
var : &str -> Span -> Expr @ text owned, at owned
num : &str -> Span -> Expr @ text shared, at owned
binop : BinaryOp -> Expr -> Expr -> Span -> Expr @ op owned, lhs owned, rhs owned, at owned
len_of : Expr -> Span -> Expr @ recv owned, at owned
assign : Expr -> Option<BinaryOp> -> Expr -> Span -> Expr @ target owned, op owned, value owned, at owned
binding : &str -> Option<TypeExpr> -> Expr -> bool -> Span -> Expr @ text owned, ty owned, value owned, is_mut owned, at owned
unfilled : &str -> &str -> Span -> Expr @ pos shared, out shared, at owned
leave_unless : Expr -> Span -> Expr @ condition owned, at owned
leave_when : Expr -> Span -> Expr @ condition owned, at owned
statements : Vec<Expr> -> Span -> Vec<Stmt> @ exprs shared, at owned
block : Vec<Expr> -> Span -> Expr @ exprs owned, at owned
refused_effect : &Effect -> bool @ __vlt_a0 shared
generated : &Expr -> bool @ __vlt_a0 shared
Plan.rows field
Plan.plain field
Plan.members field
Plan.traits field
Plan.locals field
Plan.next field
Plan.refused field
hash vh1:f3b638c2a00655b8a1de64b85b5331b99a0b465e97db5996e0377f35b02b66ef Plan
hash vh1:39e04367b0862a5d20e47a5aba918d6ca071e4f91e756d616f7d35c0f8c0d6bb infer_const_fns
hash vh1:5300c1e9191040e19ecc699d1a88a961da90de58fe28e1e01e0900d6af67cc06 lower
hash vh1:8da060c29f57364413d6e08014041684188a126bd6d0c24c149988c2904a1bd8 lower_site
hash vh1:44594d88bb61c6e914fc28773a02d535a72cecf0f77c00988a3d23714175ea96 check_site
