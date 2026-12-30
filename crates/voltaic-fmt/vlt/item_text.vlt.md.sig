# voltaic interface 1.0 — generated, do not edit
edition 4.0
item_text : &Item -> usize -> &str -> String ! mut moved + mut next + mut seen + mut vis + diverge @ item owned, indent owned, source owned
item_text_led : &Item -> &[Trivia] -> usize -> &str -> String ! mut moved + mut next + mut seen + mut vis + diverge @ item shared, lead shared, indent owned, source owned
class_text : &ClassDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
clause_head : &Clause -> &str -> usize -> &str -> String @ clause shared, name shared, indent shared, source shared
implied : &Refinement -> &Clause -> Expr @ refined shared, clause shared
clause_text : &Clause -> &str -> bool -> usize -> usize -> &str -> String @ clause shared, name shared, signed shared, width shared, indent shared, source shared
on_the_eq_line : &Block -> &Clause -> bool -> bool @ block shared, clause shared, signed shared
opens_a_block : &Expr -> bool @ __vlt_a0 shared
guards_text : &[Guard] -> usize -> &str -> String @ guards shared, indent shared, source shared
guard_row : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
guard_arm : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
bare_block : &Block -> Option<&Block> ! none @ block shared
inline_body : &Block -> usize -> &str -> String @ block shared, indent shared, source shared
const_text : &ConstDecl -> &str -> String @ decl shared, source shared
constructor_text : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
constructor_head : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
record_lines : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
headless_text : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
data_text : &DataDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
data_body : &DataDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
headless : &Constructor -> &DataDecl -> bool @ only shared, decl shared
errors_text : &ErrorsDecl -> usize -> String @ decl shared, indent shared
expanded_clauses : &FnDecl -> &str -> Vec<Clause> ! mut next + mut seen + diverge @ decl shared, source shared
test_of : &Guard -> Option<(String, Pattern)> ! none @ row shared
named_test : &Pattern -> &Expr -> Option<(String, Pattern)> ! none @ pattern shared, __vlt_a1 shared
is_path_binding : &Pattern -> bool @ __vlt_a0 shared
has_record : &Pattern -> bool ! diverge @ pattern shared
binds : &Pattern -> &str -> bool @ __vlt_a0 shared, name shared
words : &str -> Vec<String> @ text shared
word_char : char -> char @ c owned
mentions : &str -> &str -> bool @ text shared, name shared
unused_binding : &Pattern -> &str -> bool @ __vlt_a0 shared, text shared
is_wildcard : &Pattern -> bool @ __vlt_a0 shared
is_binary : &Pattern -> bool @ __vlt_a0 shared
is_ident : &Expr -> bool @ __vlt_a0 shared
clause_rows : &Clause -> Option<Vec<Guard>> ! none @ clause shared
ladder_equations : &Clause -> &str -> Option<Vec<Clause>> ! none + mut next + mut seen + diverge @ clause shared, source shared
fn_text : &FnDecl -> usize -> &str -> String ! mut next + mut seen + mut vis + diverge @ decl shared, indent shared, source shared
head_name : &FnDecl -> &Clause -> &str -> String @ decl shared, clause shared, source shared
import_path : &ImportDecl -> String @ decl shared
indented_hatch : &InlineRust -> bool @ decl shared
spelled_data : &DataDecl -> bool @ decl shared
uneven_or : &Pattern -> bool ! mut seen @ pattern shared
implied_receiver : &Pattern -> bool @ __vlt_a0 shared
hash vh1:d05be3705e25e86a4a8a465c83498bbb86362213e1e5316425921e45bef01e46 item_text
hash vh1:4ca462137349e64b86d69b2477416f7f3d34692bd07af902c827938d96382e03 item_text_led
hash vh1:0cc5c94949c7fa4a08aaaf63e5d90999d9d7ce16c682968dc5a0b973936dc320 class_text
hash vh1:de56b3155fd9bf1128a4c0b9fb588582c9297f541cf66d15f68e1b5c7929d6f7 clause_head
hash vh1:56dce10bc418cdfd51190ad9ef6615e565a01a8161698dc5e3bd1cd1c8c299b4 clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:d0b4c1c001f67f6358ea23606728d0bb368c7c7b8b538822b46792fca6183c03 guards_text
hash vh1:e052000c2837a2abafcfe47e6258016662d7963c63a7ef1f282394e0538c58c0 guard_row
hash vh1:62a6ca8665525005084db47f222687aa4ff02a32939178fd399f59584ae2d556 guard_arm
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:aebb8651748970d353b00fc9c87c202c44e24c6d10dbd14ede7f67055fbcca88 inline_body
hash vh1:2d01dfc9dbe8c93dc7dcf854e3f6ba55fad888bbdef89b040b740ae15b57bcb3 const_text
hash vh1:6a41002b61e176bd88a163ea9bf9e639b112bf8cd0a1595c6819483cf98d39dc constructor_text
hash vh1:99510c79c3ca0f94c7e751c7296d5535832e8fc5bfa3c2e0b754ba430ac80ecb constructor_head
hash vh1:301ec1cc0e63967dc59f37e4a96a33f4a914dca359973025520e1c5ecf6ed03f record_lines
hash vh1:33bc4ee1572882735d287a038ad8ce20826a0f678aaa04068fe482996ecf2a6f headless_text
hash vh1:10731973fa269014bac2fc00c70ca3c129104be33f0c0176254eb884eec383b1 data_text
hash vh1:09658ab56f802ee45e7cb0498e062a18ead48b8ca4a90375f294d8f01dd3a39d headless
hash vh1:c1e0b1373382e04022cb72c261ce7e692761f167e2ea46fd7627008e22a264f4 errors_text
hash vh1:9a0b4905d8d5ed48b487abde4216de602c81a80de9b8c5f6d023d5a987d3fcdd expanded_clauses
hash vh1:92b532e06224f1cbd0bce297be320e77d9244e98a1b94a0d232b35a57b6702c3 test_of
hash vh1:8e7e2b68510c80d3684a22a742a49bfbce2df39209ebdd79f420da660dc57e3e named_test
hash vh1:cabb2cd02b9779d54e7539f79c16c46ca59ef78688f19f78da847a687a44566a binds
hash vh1:4c97ee31724f2ccace3f66bf37c9e257e60bd6e8a1d423977b03d6e92d9c9372 words
hash vh1:cdb0a8c5b0c4471805b9471f9f874f0589ca8df4a578ee042b3191888d1a434b word_char
hash vh1:9adb94df732159cbdb9a49b6b292c8493f85a958b14538fe188fdc3bb8a1b197 mentions
hash vh1:330a70cf918282f4f51816ec593c3395555f366917f4bf196c7df31143fa9be8 unused_binding
hash vh1:19f6d01cb2476b49ca77a2ae9317bc62c070c9f807abd816342fd245d6a7ce10 is_wildcard
hash vh1:412f631f08cb6850d1652652d53c87a4e1e65905f9260b9c80dfa09bf7a405e0 is_ident
hash vh1:302824fdd2c1f2643c6c8941f9634e6e4fd1a47c41f91e94cc1cbe37c0860876 clause_rows
hash vh1:c3aa41f8384b9409df8f9f53ccbe76f045594d2d8708f4657dd04012b177d276 ladder_equations
hash vh1:3478a80bab05f5404e1a68431aca33ed3d8175bad0e7224986f61b8d6662585e fn_text
hash vh1:e859e3779e671f96cd7c150a64d4b5a3c83f2cc07240e547cc19b619f97f6cbc import_path
hash vh1:dca294485cb663cf4546cbfae733352813a3c3dffb9269e0ae946c9d662c3489 spelled_data
hash vh1:f20dd274302f59115d653f440fc35c3592d0a0b330afa5b617481944ea73c5e3 implied_receiver
