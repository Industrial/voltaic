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
guard_row : &Block -> bool -> usize -> &str -> String @ body shared, last shared, indent shared, source shared
guard_arm : &Block -> bool -> usize -> &str -> String @ body shared, last shared, indent shared, source shared
broken_record : &Block -> bool -> usize -> &str -> bool @ body shared, last shared, indent shared, source shared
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
hash vh1:51ffa08b39ba74c0165062e084c47bc54ff24d233d70602d5d24b01bae1bb248 item_text
hash vh1:af1bb0dcae49862833c4d1d72a7df2ce42d7ae327f260df86faea5c5f7e282e5 item_text_led
hash vh1:2a3b86414d0a2174808bbce73ab33f0ae9cd02bfffbd1581c0f82e0a3f514d80 class_text
hash vh1:7dbb8da9f071d4554da0a2f649bc2315a7f8f474ce31eea5278396aeaabafdbd clause_head
hash vh1:de047f0adba2d3f9e26d421dd2b2c3e8c0947c9e1237bbc9ceea4f96884904b5 clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:ef8bdf2c1e4b4e5cbdf47c7c710c1c8234f7c937b5395a39ddd3f13c072ddefb guards_text
hash vh1:3f2726805f4b3559bef73f81e7d296548a73bba43855e14dd956cc10e1051748 guard_row
hash vh1:38fef8fe8e420c7f7e088c354050d6dc3bc749c1c98a95dbc86dd905dbdf662d guard_arm
hash vh1:4076339346f26546f8f15f5baa66ab95a0509e09e6b55e26573c33975bc713bb broken_record
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:97a6e13a8b7e1fab7bfcb92e7d78e3b559d9884e09e87645d78cb599306a3eeb inline_body
hash vh1:f40757fe58e9ce62b24ed182e95939d0c53f9715a39ae7701dd960ff9866e9f1 const_text
hash vh1:d300dbd264864d8316533194521cddd5afa57ad7687cba19b92bf0cf37e19efc constructor_text
hash vh1:d47cfe8af5968af4392d37cc72ee27e1e555bcad4834df018809cec3783b5235 constructor_head
hash vh1:6fdd1f4dd1aae438731d4a7920f2f4101ac7eb97dd52ac4fb967848fc53dde1f record_lines
hash vh1:d18d8ac115b72ae898085c2653bc14ba1408b962599ab655cf1f68aae62f7b33 headless_text
hash vh1:389ffd4dfc496d35d7966b1d519693047c8c38da2987e41c0f6f640ada92b257 data_text
hash vh1:09658ab56f802ee45e7cb0498e062a18ead48b8ca4a90375f294d8f01dd3a39d headless
hash vh1:c1e0b1373382e04022cb72c261ce7e692761f167e2ea46fd7627008e22a264f4 errors_text
hash vh1:20955406ab8c58c4a5db27256e14a343d58ec3feea7eadb19cbfbc75d8393223 expanded_clauses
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
hash vh1:d34d89a6321aa3187e271811d388e20a6a34428809448156cf61104c35d5aef4 ladder_equations
hash vh1:8ab3f912f5556cd8e58470163265c29a11f0d2afe3932e2ca20cbe07ac8bf96b fn_text
hash vh1:e859e3779e671f96cd7c150a64d4b5a3c83f2cc07240e547cc19b619f97f6cbc import_path
hash vh1:dca294485cb663cf4546cbfae733352813a3c3dffb9269e0ae946c9d662c3489 spelled_data
hash vh1:f20dd274302f59115d653f440fc35c3592d0a0b330afa5b617481944ea73c5e3 implied_receiver
