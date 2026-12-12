# voltaic 2 signature sidecar — generated, do not edit
value : &Expr -> &Scope -> usize -> Result<String, String> ! fail String @ expr shared, scope shared, indent shared
tail : &Expr -> &Scope -> usize -> bool -> Result<String, String> ! fail String @ expr shared, scope shared, indent shared, wrap shared
block_lines : &Block -> &Scope -> usize -> Option<bool> -> Result<String, String> ! fail String @ block shared, scope shared, indent shared, ending shared
closing : &Expr -> &Scope -> usize -> Option<bool> -> Result<String, String> ! fail String @ expr shared, scope shared, indent shared, ending shared
statement : &Expr -> &Scope -> usize -> Result<String, String> ! fail String @ __vlt_a0 shared, scope shared, indent shared
binding_line : &Binding -> &Scope -> usize -> Result<String, String> ! fail String @ binding shared, scope shared, indent shared
block_value : &Block -> &Scope -> usize -> Result<String, String> ! fail String @ block shared, scope shared, indent shared
if_text : &Condition -> &Block -> Option<&Block> -> &Scope -> usize -> bool -> Result<String, String> ! fail String @ condition shared, then_block shared, otherwise shared, scope shared, indent shared, ending shared
condition_value : &Condition -> &Scope -> usize -> Result<String, String> ! fail String @ condition shared, scope shared, indent shared
case_text : &Expr -> &[CaseArm] -> &Scope -> usize -> bool -> Result<String, String> ! fail String @ scrutinee shared, arms shared, scope shared, indent shared, ending shared
arm_lines : &[CaseArm] -> &Scope -> usize -> Option<bool> -> Result<String, String> ! fail String @ arms shared, scope shared, indent shared, ending shared
values : &[Expr] -> &Scope -> usize -> Result<Vec<String>, String> ! fail String @ items shared, scope shared, indent shared
identifier : &str -> &Scope -> Result<String, String> ! fail String @ name owned, scope shared
path_value : &str -> &Scope -> Result<String, String> ! fail String @ text shared, scope shared
number : &str -> Result<String, String> ! fail String @ text shared
string_literal : &str -> Result<String, String> ! fail String @ text shared
character : char -> Result<String, String> ! fail String @ c shared
member : &str -> String @ name owned
index_value : &Expr -> &Expr -> &Scope -> usize -> Result<String, String> ! fail String @ recv shared, index shared, scope shared, indent shared
call_value : &Expr -> &[Expr] -> &Scope -> usize -> Result<String, String> ! fail String @ callee shared, args shared, scope shared, indent shared
named_call : &str -> &[Expr] -> &Scope -> usize -> Result<String, String> ! fail String @ name shared, args shared, scope shared, indent shared
invoke : &str -> &[String] -> &Scope -> Result<String, String> ! fail String @ target shared, parts shared, scope shared
real_arguments : &[Expr] -> &[Expr] @ args shared
method_value : &str -> &Expr -> &[Expr] -> &Scope -> usize -> Result<String, String> ! fail String @ name shared, recv shared, args shared, scope shared, indent shared
unhinted : &str -> &[String] -> bool -> &str -> &[String] -> &Scope -> Result<String, String> ! fail String @ name owned, owners shared, known shared, subject owned, rest owned, scope shared
user_method : &str -> &str -> &str -> &[String] -> &Scope -> Result<String, String> ! fail String @ owner shared, name shared, subject shared, rest shared, scope shared
standard : &str -> usize -> bool @ name owned, count owned
standard_text : &str -> &str -> &[String] -> String @ name shared, subject shared, rest shared
binary_value : BinaryOp -> &Expr -> &Expr -> &Scope -> usize -> Result<String, String> ! fail String @ op shared, lhs shared, rhs shared, scope shared, indent shared
arithmetic : &str -> &str -> &str -> &Scope -> Result<String, String> ! fail String @ name shared, left shared, right shared, scope shared
lazy : &str -> &str -> &str -> Result<String, String> ! fail String @ symbol shared, left shared, right shared
unary_value : UnaryOp -> &Expr -> &Scope -> usize -> Result<String, String> ! fail String @ op shared, operand shared, scope shared, indent shared
try_value : &Expr -> &Scope -> usize -> Result<String, String> ! fail String @ inner shared, scope shared, indent shared
record_value : &Expr -> &[FieldInit] -> bool -> &Scope -> usize -> Result<String, String> ! fail String @ head shared, fields shared, has_base shared, scope shared, indent shared
unsupported : &Expr -> String @ __vlt_a0 shared
TRY_REASON : &str
