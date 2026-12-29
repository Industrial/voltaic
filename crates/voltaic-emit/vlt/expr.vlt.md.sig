# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
instance Drop ArityScope
hash vh1:15091fe35f098af04078da9ead46032a86ca313f8713166af057de121e7c11ba fill_holes
hash vh1:34bbee242af44b3eb87a171e7b4f34bad6adfcbd8ba34306f7803d80a603b11d emit_dot
hash vh1:6b7127e95be817e627ca33340a0c059693879f783c5e708eef3237f3f70f9c2f emit_application
hash vh1:e8b59e7b0aefc36ecc6b262cac9d6e81714b955cfec1ef7e8df190d6c39b3c25 ArityScope
hash vh1:58e6728ea6eba4e2671052d0f1a7c6b08cfde582b25e67817d7812721cabf8eb ArityScope::enter
hash vh1:9cbb1dde7206fd6db096c374ba583e34d273299b9d2e36f623836647ba3c6bae ArityScope::arity_of
hash vh1:7e8cdf15ea4dc5c44865466bcec608facd8a529935d4e06f34f6a970fa95ba89 ArityTable
hash vh1:ea345ac319db472f997fcb012b1cd51244d7e3da41f2dc242c4d14747ba3fb3c ArityTable::arity_of
hash vh1:f15633301675b07d89a48d74a74947cdee95ffdc17d1d3c52d3244ebc441c208 ArityTable::from_items
hash vh1:0e9faf7304c5c8feaddaec14807ea372e08a67497066f3312d3f66325fa7c1cd chain
hash vh1:0dcb09c17dd5fc5de2d718e198ee31941e2c9d41c819dc6d88f1582812a79a09 CHAIN_WIDTH
hash vh1:aa473fb53ecb3b6ea449d3bfdc8386c66aeb46a5a080d3c39a342433bd5bd94d closure
hash vh1:f0089d5dd2d04ef50e2997b3a254085b29d78f7670621d44613ab08527a81bca closure_param
hash vh1:25b1a4bae3a1a0c119543dd1950785a57f3dc2cf5ee15a3966fe56ae89d46f22 coalesce
hash vh1:0e60729310b16417456ff28563472fd5b43085d02fc800719a9e917009b9e1c3 emit_expr
hash vh1:be977e5ded2c261234c156896c8a976cb5f547ca1d102f8e8979820e0270cc2a emit_binary_build
hash vh1:cd3d4a150384c44e22ebec99254971ea7db7d5147181887ecde4de58b2d9af16 expr_list
hash vh1:052fee03557576d7bbaf4a44e27c4243f8f3986ab49b2eb8cd30d4972b942cff field_value
hash vh1:fe32a0210b7dfe6a5f5e74035eb76ba6feb28fcf922e65fae2a81327da41a662 FN_CALL_WIDTH
hash vh1:a4443a9dd1448ad7daaeb6a431fb99124c0fd9e48e2aa1d629f7fb08854e71bb macro_call
hash vh1:b81d3d7ce185f40c37fd560fab8bd808d35cbe81c6908adf094ae7600485fc63 is_format_slot
hash vh1:483f9432a1c99ba7d3870440250eb2f3790069655d05dcecddb46a559525c126 macro_argument
hash vh1:1d032330b6cbbb6888ec990370881d819bfa982a943d70516e088220de84c441 method_ref
hash vh1:6a3e6a4708ecb6e36d1efdcbfdf525462563a69483221d6d73161416eacc36fc missing_arity
hash vh1:b00c8d8ca4435ddcdd62768bb0e935e9af7b6ddf52217eb45d7f55a46a57a1b0 emit_over
hash vh1:ccb8f93b0007faba2abe2de53d8a87f4461f9e59f8fe96d1147137f1cb71c152 receiver
hash vh1:a0c8ab6708b7abf65a272cfdad75e1b0788787702ae8a0fe85e88f94097e76c8 emit_section
hash vh1:88894745a6c3dd78273471e6e9dfec9e9a8cfee24fb61b79bc160ea779bce9b7 sole_expression
hash vh1:b7d1b0ab3de344b300fd8315c3e99fb9b537cb68178c600288862b35352ecec2 parenthesised_field
hash vh1:901f66ad6e0f1fb800a5897702cedb6e20c767b3445632dbc77227eec23b5aaa unparen
hash vh1:e217ad96eeaeb577dca7ad46c39fe059eff459f9bc83463e3efc3b3062d8ae11 emit_with_map
hash vh1:429b6100da367778dc7b66bf77b2b934a14dc6f7e7066234effabb420aa552d0 wraps_as_receiver
hash vh1:e9cfea69e481c01c864147b07bdff6fc595a185fd73c7189f1268b1dcd100fcc at_line_start
