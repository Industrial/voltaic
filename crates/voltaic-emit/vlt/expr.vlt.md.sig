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
hash vh1:6b3b3f0cc74d31d040bab703d8896baba0f1c79801ac94a40d27a99c9007ba98 fill_holes
hash vh1:7a57640a0af2ca110efa214eb85a9abbf0cc6f4536de55c1a0938db808e88166 emit_dot
hash vh1:246f163825c6d11946493ac31f6cd73fdb5a91b6385e54a1d38be7346a64cf20 emit_application
hash vh1:e8b59e7b0aefc36ecc6b262cac9d6e81714b955cfec1ef7e8df190d6c39b3c25 ArityScope
hash vh1:58e6728ea6eba4e2671052d0f1a7c6b08cfde582b25e67817d7812721cabf8eb ArityScope::enter
hash vh1:9cbb1dde7206fd6db096c374ba583e34d273299b9d2e36f623836647ba3c6bae ArityScope::arity_of
hash vh1:7e8cdf15ea4dc5c44865466bcec608facd8a529935d4e06f34f6a970fa95ba89 ArityTable
hash vh1:ea345ac319db472f997fcb012b1cd51244d7e3da41f2dc242c4d14747ba3fb3c ArityTable::arity_of
hash vh1:25c39a31ec5bbc622f25110dc96821e852426a5624f21a315deb9f6941e27905 ArityTable::from_items
hash vh1:29da8c750c7fadf8608764ab57a241d69295c5e797a90c960e9aa1ed297a7dd3 chain
hash vh1:0dcb09c17dd5fc5de2d718e198ee31941e2c9d41c819dc6d88f1582812a79a09 CHAIN_WIDTH
hash vh1:aa473fb53ecb3b6ea449d3bfdc8386c66aeb46a5a080d3c39a342433bd5bd94d closure
hash vh1:f0089d5dd2d04ef50e2997b3a254085b29d78f7670621d44613ab08527a81bca closure_param
hash vh1:b7ea78893ac5af2d2791490923e15814a9eacb1297df378e8ec3c8959a56200c coalesce
hash vh1:472cdd846a7d5febdcf69868e821f4bc91bc1ab3f77c9e77ac9537e02ab15d1a emit_expr
hash vh1:685634eafbc34ea222a6faa069e30ec72e6df388fd8b244b0905221740ab6251 emit_binary_build
hash vh1:10ee4878bb4a565fb86d80c823e8eee1e1cbec59b0f70c3d675ee2df55d2480f expr_list
hash vh1:addddfc7f2dda9106725940f76b053707d8b289f7e4af9fee5dac1de9d24b130 field_value
hash vh1:fe32a0210b7dfe6a5f5e74035eb76ba6feb28fcf922e65fae2a81327da41a662 FN_CALL_WIDTH
hash vh1:128a521b7dbee3388ac88142e12a5e896f722980adea858ce0bf3483ab7f6bbb macro_call
hash vh1:b81d3d7ce185f40c37fd560fab8bd808d35cbe81c6908adf094ae7600485fc63 is_format_slot
hash vh1:c5159853bbef74c69d930d18cdd344b3a80a4ff3c1832521f7ded15a931bade2 macro_argument
hash vh1:5787d82b78fc5e8307eb6b6eafde466716826febe99a5b5ac30bae777225657a method_ref
hash vh1:c12933d5fec8fc118c7aa8c58510760defb7d40efb4ec9ccbdf5024efbd138a6 missing_arity
hash vh1:bdb42c129597583bf493b428135aa1105d376e5cfacbddccebb5e9d65e5128ea emit_over
hash vh1:1a6477e64c0dafafe669b1b16d51363d7139da584d0f69451632eb4a567e4931 receiver
hash vh1:e2d5018de08749590377caf3b3b436e5e9a01da3b79388f666d914a6d3dc623b emit_section
hash vh1:42cfa8cbeb038c4309fe09ad6be2fd1429829c0d7c27a771f4e6c080567a4ca7 sole_expression
hash vh1:b7d1b0ab3de344b300fd8315c3e99fb9b537cb68178c600288862b35352ecec2 parenthesised_field
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:6a2dbdb0be48a883d042db0e6112243a3729f522aebadc2bc6265e0a54e2d5c4 emit_with_map
hash vh1:099d3aebe6ff0a59fda69b27ef07bb3a278dbd57175eea8255df23d43db7592c wraps_as_receiver
hash vh1:89de3c04b2065617ef3ee3ffe1147b1e020c58b8dd35e88da62edc6b71e9054b at_line_start
