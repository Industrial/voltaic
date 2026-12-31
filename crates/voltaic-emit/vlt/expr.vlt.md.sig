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
hash vh1:b7c4884b6620c65d931f971690e52b204c998c677835f89ccbcf16c64acf6a56 emit_dot
hash vh1:83a9d41045f5905241c929b63f6d81f0ef18a3bdf694047870a2cbe7463b9de8 emit_application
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
hash vh1:25f84e70088211355b0cd44600982122b5ad476c71a861612aefd57b508dfb71 coalesce
hash vh1:d20c1705885cc12291cf5b00b347479075346a8831dcfe434ba05ff7454ceead emit_expr
hash vh1:2bdb9cc91e9eec1ea28033eb17499c11e239d9c9e3c94849257fa9c61d96aaa0 emit_binary_build
hash vh1:31e1f44ac2e8e6d5261841956c51ef959baf30e1d49cf6626ec8afd9dd847a02 expr_list
hash vh1:e090403c2c33d657997485bcd8ee504353b466f4945f05783245fa8782c3aca9 field_value
hash vh1:fe32a0210b7dfe6a5f5e74035eb76ba6feb28fcf922e65fae2a81327da41a662 FN_CALL_WIDTH
hash vh1:013ea0fc7a8533f80e7fcb33e24763d16065dba2946e03236e9c08561519b1a3 macro_call
hash vh1:b81d3d7ce185f40c37fd560fab8bd808d35cbe81c6908adf094ae7600485fc63 is_format_slot
hash vh1:41557bad2e28d309092edf7667770b33e18cea814fe0560d990455533c7afd01 macro_argument
hash vh1:e409f0b54b5fe0ff0facd8a6bfdefc61525f88f8bdd0b3449ab01f0e9bae539b method_ref
hash vh1:c12933d5fec8fc118c7aa8c58510760defb7d40efb4ec9ccbdf5024efbd138a6 missing_arity
hash vh1:abb4812c7a9414cdf889a4e1138029b4720a783293a595c088816234d6ebb44e emit_over
hash vh1:3944ae376707fb6b9bdaa1fe628e07035346e594e51b3690a229c8e00685aae7 receiver
hash vh1:56a134f0c3b6fd4a1737257cadf5588cf1707ea737e578c04ce0521181ba6cbe emit_section
hash vh1:8d92c65b421807f0080dddcc7073f876a4bb1fb939bfc32547a8c729a27136a7 sole_expression
hash vh1:b7d1b0ab3de344b300fd8315c3e99fb9b537cb68178c600288862b35352ecec2 parenthesised_field
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:da3006676cc5fd7fc7d79d5cd4697aab6a86544363f4874b6e3cfb6a5b51febc emit_with_map
hash vh1:099d3aebe6ff0a59fda69b27ef07bb3a278dbd57175eea8255df23d43db7592c wraps_as_receiver
hash vh1:89de3c04b2065617ef3ee3ffe1147b1e020c58b8dd35e88da62edc6b71e9054b at_line_start
