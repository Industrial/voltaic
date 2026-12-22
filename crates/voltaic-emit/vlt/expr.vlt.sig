# voltaic 2 signature sidecar — generated, do not edit
fill_holes : &[Expr] -> &[String] -> Vec<Expr> ! mut taken @ args shared, params shared
emit_dot : &Expr -> &Ident -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ recv shared, name shared, args shared, indent owned
chain_link : &Expr -> usize -> Option<(String, &Expr)> ! none + diverge @ e shared, indent shared
emit_application : &Expr -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ callee shared, args owned, indent owned
enter : ArityTable -> ArityScope @ table shared
arity_of : &str -> Option<usize> ! none + diverge @ name shared
drop : ArityScope -> () @ it unique
gather : ArityTable -> &[Item] -> &mut Vec<String> -> () @ it unique, items shared, ambiguous shared
arity_of : ArityTable -> &str -> Option<usize> ! none + diverge @ it shared, name shared
from_items : &[Item] -> ArityTable @ items shared
chain : &str -> &[String] -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ receiver shared, segments shared, base shared
closure : &[String] -> &str -> String @ params shared, body shared
closure_param : usize -> String @ index shared
coalesce : &Expr -> &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ lhs shared, rhs shared, indent shared
emit_expr : &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ e owned, indent owned
emit_binary_build : &[voltaic_ast::BitValue] -> Option<&Expr> -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ fields shared, tail shared, indent shared
bit_term : &voltaic_ast::BitValue -> usize -> &str -> usize -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ field shared, shift shared, run_type shared, run_bits shared, indent shared
expr_list : &[Expr] -> usize -> String ! diverge @ args shared, indent shared
field_value : &FieldInit -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ f shared, indent owned
macro_call : &str -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ name shared, args shared, indent shared
packs_after : &[String] -> usize -> usize -> bool @ parts shared, before shared, inner shared
simple_text : &str -> bool @ text shared
is_print_call : &Expr -> &[Expr] -> bool @ __vlt_a0 shared, args shared
is_string_literal : &Expr -> bool @ __vlt_a0 shared
is_format_slot : &str -> usize -> bool @ name shared, index shared
macro_arguments : &str -> &[Expr] -> usize -> Vec<String> ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ name shared, args shared, indent shared
woven : &Expr -> &[Expr] -> usize -> Option<Vec<String>> ! none + mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ arg shared, rest shared, indent shared
macro_argument : &Expr -> bool -> usize -> usize -> Vec<String> ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ arg shared, format_slot shared, trailing shared, indent shared
method_ref : &Ident -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ name shared, args shared, indent shared
missing_arity : &Expr -> &[Expr] -> Option<usize> ! none @ callee shared, args shared
emit_over : &[Ident] -> &Expr -> &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ selector shared, function shared, place shared, indent shared
receiver : &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ e shared, indent shared
emit_section : &Section -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ section shared, indent shared
sole_expression : &Guard -> usize -> Option<String> ! none @ row shared, indent shared
parenthesised_field : &Expr -> bool @ callee shared
ends_in_cast : &Expr -> bool @ __vlt_a0 shared
emit_chain : &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ e shared, indent owned
chain_from : String -> &[(BinaryOp, &Expr)] -> usize -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ left shared, links shared, at shared, indent shared
plain_operand : &Expr -> bool @ __vlt_a0 shared
left_of : &BinaryOp -> &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ op shared, lhs owned, indent owned
unparen : &Expr -> &Expr @ expr shared
ident : &str -> Expr @ text shared
paren : Expr -> Expr @ inner owned
emit_with_map : &Program -> &str -> &str -> (String, SourceMap) ! diverge @ program shared, source shared, source_path owned
emit_mode : &Expr -> &str -> usize -> String ! mut at + mut chain + mut k + mut next + mut r + mut taken + diverge @ inner shared, mode shared, indent shared
wraps_as_receiver : &Expr -> bool @ e shared
at_line_start : String -> usize -> String @ text owned, indent shared
CHAIN_WIDTH : usize
FN_CALL_WIDTH : usize
ArityScope.previous field
ArityScope.enter method
ArityScope.arity_of method
ArityScope.drop method
ArityTable.arities field
ArityTable.gather method
ArityTable.arity_of method
ArityTable.from_items method
