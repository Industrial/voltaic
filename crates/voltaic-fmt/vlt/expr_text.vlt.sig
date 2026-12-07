# voltaic 2 signature sidecar — generated, do not edit
expr_text : &Expr -> u8 -> usize -> &str -> String ! none + mut first + mut head @ expr owned, required owned, indent owned, source owned
argument : &Expr -> usize -> &str -> String ! none + mut first + mut head @ expr owned, indent owned, source owned
is_unit : &Expr -> bool @ expr shared
stands_alone : &Expr -> bool ! none @ expr shared
opens_a_chain : &Expr -> bool ! none @ expr shared
can_drop_paren : &Expr -> u8 -> bool ! none @ inner shared, required shared
comma_list : &[Expr] -> usize -> &str -> String @ items shared, indent shared, source shared
comprehension_text : &Expr -> &[Qualifier] -> usize -> &str -> String ! none + mut first + mut head @ element shared, qualifiers shared, indent shared, source shared
above_bitor : u8
list_text : &[Expr] -> usize -> &str -> String @ items shared, indent shared, source shared
dollar_text : &Expr -> &Expr -> usize -> &str -> String ! mut first + mut head @ callee shared, arg shared, indent shared, source shared
head_text : &Expr -> usize -> &str -> String ! none + mut first + mut head @ expr owned, indent owned, source owned
function_text : &Expr -> u8 -> usize -> &str -> Option<String> ! none + mut first + mut head @ expr shared, required shared, indent shared, source shared
method_parts : &Expr -> Option<(&Ident, &[Expr])> ! none @ expr shared
receiver_first : &Expr -> Option<(&Ident, &Expr, &[Expr])> ! none @ expr shared
receiver_first_text : &Expr -> usize -> &str -> String ! none + mut first + mut head @ expr owned, indent owned, source owned
is_hole : &Expr -> bool @ expr shared
leads_a_chain : &Expr -> bool ! none @ expr shared
takes_a_dollar : &Expr -> &[Expr] -> bool ! none @ callee shared, args shared
is_compound : &Expr -> bool ! none @ expr shared
unparen : &Expr -> &Expr @ expr shared
field_callee_text : &Expr -> usize -> &str -> Option<String> ! none + mut first + mut head @ callee shared, indent shared, source shared
field_read : &Expr -> bool @ expr shared
lambda_text : &[Param] -> &Expr -> bool -> usize -> &str -> String ! none + mut first + mut head @ params shared, body shared, is_move shared, indent shared, source shared
param_text : &Param -> String @ param shared
literal_text : &Expr -> &str -> String @ expr owned, source shared
stored : &Expr -> String @ expr shared
macro_call_text : &str -> &[Expr] -> usize -> &str -> String ! none + mut first + mut head @ name shared, args shared, indent shared, source shared
operand : &Expr -> u8 -> usize -> &str -> String ! none + mut first + mut head @ expr owned, required owned, indent owned, source owned
pipeline_text : &Expr -> &Expr -> usize -> &str -> String ! none + mut first + mut head @ lhs shared, rhs shared, indent shared, source shared
stage_text : &Expr -> u8 -> usize -> &str -> String ! none + mut first + mut head @ stage shared, required shared, indent shared, source shared
power_of : &Expr -> Option<u8> ! none @ expr shared
reaches_right : &Expr -> bool @ expr shared
open_on_the_right : &Expr -> bool ! none @ expr owned
deref_text : &Expr -> &str @ e shared
receiver : &Expr -> usize -> &str -> String ! none + mut first + mut head @ expr owned, indent owned, source owned
no_real_arguments : &[Expr] -> bool @ args shared
takes_a_postfix : &Expr -> bool ! none @ expr shared
record_text : &Expr -> &[FieldInit] -> Option<&Expr> -> usize -> &str -> String ! none + mut first + mut head @ head shared, fields shared, base shared, indent shared, source shared
rust_hatch_text : &str -> usize -> String @ code shared, indent shared
macro_verbatim_text : &str -> char -> &str -> bool -> usize -> String @ name shared, open shared, body shared, indented shared, indent shared
section_text : &Section -> usize -> &str -> String ! none + mut first + mut head @ section shared, indent shared, source shared
