# voltaic interface 1.0 — generated, do not edit
edition 4.0
fill_holes : &[Expr] -> &[String] -> Vec<Expr> ! mut taken @ args shared, params shared
emit_dot : &Expr -> &Ident -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ recv shared, name shared, args shared, indent shared
chain_link : &Expr -> usize -> Option<(String, &Expr)> ! none + diverge @ e shared, indent shared
emit_application : &Expr -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ callee shared, args owned, indent owned
enter : ArityTable -> ArityScope @ table shared
arity_of : &str -> Option<usize> ! none + diverge @ name shared
drop : ArityScope -> () @ it unique
gather : ArityTable -> &[Item] -> &mut Vec<String> -> () @ it unique, items shared, ambiguous shared
arity_of : ArityTable -> &str -> Option<usize> ! none + diverge @ it shared, name shared
from_items : &[Item] -> ArityTable @ items shared
chain : &str -> &[String] -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ receiver shared, segments shared, base shared
closure : &[String] -> &str -> String @ params shared, body shared
closure_param : usize -> String @ index shared
coalesce : &Expr -> &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ lhs shared, rhs shared, indent shared
emit_expr : &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ e owned, indent owned
emit_binary_build : &[voltaic_ast::BitValue] -> Option<&Expr> -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ fields shared, tail shared, indent shared
bit_term : &voltaic_ast::BitValue -> usize -> &str -> usize -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ field shared, shift shared, run_type shared, run_bits shared, indent shared
expr_list : &[Expr] -> usize -> String ! diverge @ args shared, indent shared
field_value : &FieldInit -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ f shared, indent owned
macro_call : &str -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ name shared, args shared, indent shared
packs_after : &[String] -> usize -> usize -> bool @ parts shared, before shared, inner shared
simple_text : &str -> bool @ text shared
is_print_call : &Expr -> &[Expr] -> bool @ __vlt_a0 shared, args shared
is_string_literal : &Expr -> bool @ __vlt_a0 shared
is_format_slot : &str -> usize -> bool @ name shared, index shared
macro_arguments : &str -> &[Expr] -> usize -> Vec<String> ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ name shared, args shared, indent shared
woven : &Expr -> &[Expr] -> usize -> Option<Vec<String>> ! none + mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ arg shared, rest shared, indent shared
macro_argument : &Expr -> bool -> usize -> usize -> Vec<String> ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ arg shared, format_slot shared, trailing shared, indent shared
method_ref : &Ident -> &[Expr] -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ name shared, args shared, indent shared
missing_arity : &Expr -> &[Expr] -> Option<usize> ! none @ callee shared, args shared
emit_over : &[Ident] -> &Expr -> &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ selector shared, function shared, place shared, indent shared
receiver : &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ e shared, indent shared
emit_section : &Section -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ section shared, indent shared
sole_expression : &Guard -> usize -> Option<String> ! none @ row shared, indent shared
parenthesised_field : &Expr -> bool @ callee shared
ends_in_cast : &Expr -> bool @ __vlt_a0 shared
emit_chain : &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ e shared, indent owned
chain_from : String -> &[(BinaryOp, &Expr)] -> usize -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ left shared, links shared, at shared, indent shared
plain_operand : &Expr -> bool @ __vlt_a0 shared
left_of : &BinaryOp -> &Expr -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ op shared, lhs owned, indent owned
unparen : &Expr -> &Expr @ expr shared
ident : &str -> Expr @ text shared
paren : Expr -> Expr @ inner owned
emit_with_map : &Program -> &str -> &str -> (String, SourceMap) ! diverge @ program shared, source shared, source_path owned
emit_mode : &Expr -> &str -> usize -> String ! mut at + mut chain + mut k + mut next + mut node + mut r + mut taken + diverge @ inner shared, mode shared, indent shared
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
instance Drop ArityScope
hash vh1:f8dcf64243ae6b1e6f65b5db5803d25c29c7b9d6eec4627930f88a6f0ea18810 fill_holes
hash vh1:87b5591eacd4bba92c0fad04902435f529b1640070aae6715954f7665ebef917 emit_dot
hash vh1:ff0bda9dd4a78b8e48aff668a8ce9420fa9bcf1dd189cd1abf51fe2573bc41a4 emit_application
hash vh1:e8b59e7b0aefc36ecc6b262cac9d6e81714b955cfec1ef7e8df190d6c39b3c25 ArityScope
hash vh1:58e6728ea6eba4e2671052d0f1a7c6b08cfde582b25e67817d7812721cabf8eb ArityScope::enter
hash vh1:9cbb1dde7206fd6db096c374ba583e34d273299b9d2e36f623836647ba3c6bae ArityScope::arity_of
hash vh1:7e8cdf15ea4dc5c44865466bcec608facd8a529935d4e06f34f6a970fa95ba89 ArityTable
hash vh1:ea345ac319db472f997fcb012b1cd51244d7e3da41f2dc242c4d14747ba3fb3c ArityTable::arity_of
hash vh1:cc589e4ef1468444eeb2373a3846fc91117f30be7a8a6d5548feecd65f41ce9b ArityTable::from_items
hash vh1:91d82b907f2b0a5b8d56189b514abd99ffeb81967d3e53dca9d02919879df3bb chain
hash vh1:0221bed179b52dc35dd82b96156c7d08d2545892c3ca53c5056fdccf09fe43bd CHAIN_WIDTH
hash vh1:aa473fb53ecb3b6ea449d3bfdc8386c66aeb46a5a080d3c39a342433bd5bd94d closure
hash vh1:f0089d5dd2d04ef50e2997b3a254085b29d78f7670621d44613ab08527a81bca closure_param
hash vh1:74827ab9bc17af4614be189dc8d3ccf484e29b47d4a5b05c4e62859c3be470a6 coalesce
hash vh1:309e2145ba0c32955489bb0ff82cb091f1f4120a530bf769e915437fc62f7cda emit_expr
hash vh1:fd304c8b04f742e60c0ef71ad9c4bbd0c93afef68f8ead604b7d195d1f19fd96 emit_binary_build
hash vh1:f190d04b03569c669cd2f9f8639e13def09237b5d3b4f01a4cf9e5193ecc3b5a expr_list
hash vh1:98e5510a6aece890448b3d2bdc5a9d1ea5c83946572aa03ad09ea19e63f3af0b field_value
hash vh1:b1e2c4d4320dbc753b908cefb51f1f950a2a99385704a2bc7d05f90396bece8f FN_CALL_WIDTH
hash vh1:15f58a0e70eb563cfa3849b6557e64966b981e19ebc8dda033324f4bbb3aa004 macro_call
hash vh1:b81d3d7ce185f40c37fd560fab8bd808d35cbe81c6908adf094ae7600485fc63 is_format_slot
hash vh1:9a60f92570f9a53dfd309917da6298733ad7c9575924aa2285c54f9aed82e358 macro_argument
hash vh1:0f85f858afa86f9ebc2665e09ea3fd6f2d41a44bef4469601bdb8bfe80af36ac method_ref
hash vh1:c12933d5fec8fc118c7aa8c58510760defb7d40efb4ec9ccbdf5024efbd138a6 missing_arity
hash vh1:eb32de60c45c65c532aef2a088250ab48f22dd78ab798d254b81d0bc5e6edd80 emit_over
hash vh1:40e5522339d2553f3cd1c9ee0ba8cd47134e202298f4c7b7b3cc01a76561d8ee receiver
hash vh1:57103d60f844509573330c46fac80a26b756da02d10d70d1844d6820bfe449c7 emit_section
hash vh1:6a2f997de36ce469ecbe2206b8a03aeae73805e25aa5989966cbae8da256f102 sole_expression
hash vh1:b7d1b0ab3de344b300fd8315c3e99fb9b537cb68178c600288862b35352ecec2 parenthesised_field
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:a626dd5e496f9a00793041fecc2192e365034966a2fe2caa0e4468b8796606aa emit_with_map
hash vh1:099d3aebe6ff0a59fda69b27ef07bb3a278dbd57175eea8255df23d43db7592c wraps_as_receiver
hash vh1:5f63a003e68ea1850408c952b156846bf9935b62d5fe78afb7d22dce5e83971b at_line_start
