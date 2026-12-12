# voltaic 2 signature sidecar — generated, do not edit
fill_holes : &[Expr] -> &[String] -> Vec<Expr> ! mut taken @ args shared, params shared
emit_dot : &Expr -> &Ident -> &[Expr] -> usize -> String ! mut chain + mut taken @ recv shared, name shared, args shared, indent shared
emit_application : &Expr -> &[Expr] -> usize -> String ! none + mut chain + mut taken @ callee shared, args owned, indent owned
enter : ArityTable -> ArityScope @ table shared
arity_of : &str -> Option<usize> ! none @ name shared
drop : ArityScope -> () @ it shared
gather : ArityTable -> &[Item] -> &mut Vec<String> -> () @ it shared, items shared, ambiguous shared
arity_of : ArityTable -> &str -> Option<usize> ! none @ it shared, name shared
from_items : &[Item] -> ArityTable @ items shared
chain : &str -> &[String] -> usize -> String ! none + mut chain + mut taken @ receiver shared, segments shared, base shared
closure : &[String] -> &str -> String @ params shared, body shared
closure_param : usize -> String @ index shared
coalesce : &Expr -> &Expr -> usize -> String ! mut chain + mut taken @ lhs shared, rhs shared, indent shared
emit_expr : &Expr -> usize -> String ! none + mut chain + mut taken @ e owned, indent owned
expr_list : &[Expr] -> usize -> String @ args shared, indent shared
field_value : &FieldInit -> usize -> String ! none + mut chain + mut taken @ f shared, indent owned
macro_call : &str -> &[Expr] -> usize -> String @ name shared, args shared, indent shared
is_print_call : &Expr -> &[Expr] -> bool @ __vlt_a0 shared, args shared
is_string_literal : &Expr -> bool @ __vlt_a0 shared
is_format_slot : &str -> usize -> bool @ name shared, index shared
macro_argument : &Expr -> bool -> usize -> Vec<String> ! none + mut chain + mut taken @ arg shared, format_slot shared, indent shared
method_ref : &Ident -> &[Expr] -> usize -> String ! mut chain + mut taken @ name shared, args shared, indent shared
missing_arity : &Expr -> &[Expr] -> Option<usize> ! none @ callee shared, args shared
emit_over : &[Ident] -> &Expr -> &Expr -> usize -> String ! none + mut chain + mut taken @ selector shared, function shared, place shared, indent shared
receiver : &Expr -> usize -> String ! none + mut chain + mut taken @ e shared, indent shared
emit_section : &Section -> usize -> String ! mut chain + mut taken @ section shared, indent shared
sole_expression : &Guard -> usize -> Option<String> ! none @ row shared, indent shared
parenthesised_field : &Expr -> bool @ callee shared
ends_in_cast : &Expr -> bool @ __vlt_a0 shared
emit_chain : &Expr -> usize -> String ! none + mut chain + mut taken @ e shared, indent owned
chain_from : String -> &[(BinaryOp, &Expr)] -> usize -> usize -> String ! none + mut chain + mut taken @ left shared, links shared, at shared, indent shared
plain_operand : &Expr -> bool @ __vlt_a0 shared
left_of : &BinaryOp -> &Expr -> usize -> String ! none + mut chain + mut taken @ op shared, lhs owned, indent owned
unparen : &Expr -> &Expr @ expr shared
ident : &str -> Expr @ text shared
paren : Expr -> Expr @ inner owned
emit_with_map : &Program -> &str -> &str -> (String, SourceMap) @ program shared, source shared, source_path owned
emit_mode : &Expr -> &str -> usize -> String ! mut chain + mut taken @ inner shared, mode shared, indent shared
wraps_as_receiver : &Expr -> bool ! none @ e shared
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
