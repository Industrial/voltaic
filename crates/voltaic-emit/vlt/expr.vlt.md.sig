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
hash vh1:924539a2c8c3ad54af36d13e595703312b847b14cbcd5f2298acbc18d0ee4832 emit_dot
hash vh1:deadef51a28facf235dc52969e3a451eb66d496bc889f92c7c65c24fc02a0613 emit_application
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
hash vh1:dba1297e7782c971f1ec0277be53c3968d592262271ed8da7e956da04881fd36 coalesce
hash vh1:8f9c54e3f55158bda84edbe83d28007d3f246a7923a42a05335f696800dc72af emit_expr
hash vh1:1a8b8256eea83678d3ec746f4b11b068f7ee553593a7860c1890ac24be811be3 emit_binary_build
hash vh1:5f5b97cc461966003eadf628f462e16e6ebd91a67671a5a0bee20f9d4f6723c0 expr_list
hash vh1:7dacb63737018077303eeb477c38e463c255505afc6fd30f098ad33608da446b field_value
hash vh1:fe32a0210b7dfe6a5f5e74035eb76ba6feb28fcf922e65fae2a81327da41a662 FN_CALL_WIDTH
hash vh1:9f1a6c674dba8e7696f99294a3ec918d24c564f13c94877c32ac29bc0fdec4db macro_call
hash vh1:b81d3d7ce185f40c37fd560fab8bd808d35cbe81c6908adf094ae7600485fc63 is_format_slot
hash vh1:90edfd80b516bd1c46143fe6155b412df86ce4d3ef4f9b7f95abee8b81b845b2 macro_argument
hash vh1:c6e5c02c6c45a1e73a793680959a389b5c87321cb22fbbaa53315ff086a241d8 method_ref
hash vh1:c12933d5fec8fc118c7aa8c58510760defb7d40efb4ec9ccbdf5024efbd138a6 missing_arity
hash vh1:42dae1dc80d47a4e12671620e96828aa60a2c777f117b41fcd83dd34cfff41bc emit_over
hash vh1:5624aafd46fa313455ab4468f910a2c6d292920b4546313299d451e842c4104f receiver
hash vh1:057c223202e67df7efc27573c45ed8cc4299011a289fd74f4d76881dba8c46f5 emit_section
hash vh1:a2bdac81ea8b19ba7042a9498f9b3f021554657f983ef4a24051b7f7757ca418 sole_expression
hash vh1:b7d1b0ab3de344b300fd8315c3e99fb9b537cb68178c600288862b35352ecec2 parenthesised_field
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:134a86b6ea9949059e94d58912ec500e8edb753d9057844b3a921a3253df2db0 emit_with_map
hash vh1:099d3aebe6ff0a59fda69b27ef07bb3a278dbd57175eea8255df23d43db7592c wraps_as_receiver
hash vh1:89de3c04b2065617ef3ee3ffe1147b1e020c58b8dd35e88da62edc6b71e9054b at_line_start
