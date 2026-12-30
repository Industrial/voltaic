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
hash vh1:09e67caf893f459f25265b1a79661259843e0ed0b0b65c6e5b6678d636116433 item_text
hash vh1:5d958d2e2c8fd22aa45a33696d45ee62ba3e1811e5298ea81f8e55bbf679f325 item_text_led
hash vh1:ad67c0858a213daaf534cc2c1162961d070acfe4e78febded5673ab6f20e4e77 class_text
hash vh1:02174d902494a05067751f4e9775849b02c730c1c3a2cc3b401321d1befeb0d7 clause_head
hash vh1:4fac059ecdc24a9f03937eaf5d450de8723ca3146caeb0897920a966c81e78dd clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:7f83908531666865245443496da87e8d39915e1910d031dafb5d4b6aba46bd19 guards_text
hash vh1:5954955f28071e277b9ecfdfa12990f5e556bab82679ca2bdc61f894c064a16c guard_row
hash vh1:1c87032fb8d4e9a985a296eeeb96cbbc8f299715d0fbf67a3625bd4c6827d3df guard_arm
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:710a4431b98399903f1f46f8ef7d72dcd5cb8f5ce3d5f35649cb25444242f50c inline_body
hash vh1:1834f1bd217861f94d910a8dba1bcc8f72cd7aff5d72ab5c7def3a62f5138816 const_text
hash vh1:6a41002b61e176bd88a163ea9bf9e639b112bf8cd0a1595c6819483cf98d39dc constructor_text
hash vh1:99510c79c3ca0f94c7e751c7296d5535832e8fc5bfa3c2e0b754ba430ac80ecb constructor_head
hash vh1:301ec1cc0e63967dc59f37e4a96a33f4a914dca359973025520e1c5ecf6ed03f record_lines
hash vh1:33bc4ee1572882735d287a038ad8ce20826a0f678aaa04068fe482996ecf2a6f headless_text
hash vh1:7d94c1340f9bbb2067d0ea49113e7862e7ecc7c1b8b83ae0847130856d2c6b1e data_text
hash vh1:09658ab56f802ee45e7cb0498e062a18ead48b8ca4a90375f294d8f01dd3a39d headless
hash vh1:8c8060b4d784eb36c89f0cc4ac4265ad8ab5c3256313ab5bcf72ac1a5a184755 errors_text
hash vh1:9d2b73c07a946c33413b7c6efe1a7f09727b80c957e4049f8818394b16ca4049 expanded_clauses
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
hash vh1:dfb12bd84d0b3cd0b94ea783734a5d2714f5d9055ab88de340c49fd20c7de534 ladder_equations
hash vh1:56c220c58b70ca78ee4eddc2bc8d0fad51b1ab9cef194a52c0435ca5c107c3ee fn_text
hash vh1:e859e3779e671f96cd7c150a64d4b5a3c83f2cc07240e547cc19b619f97f6cbc import_path
hash vh1:dca294485cb663cf4546cbfae733352813a3c3dffb9269e0ae946c9d662c3489 spelled_data
hash vh1:f20dd274302f59115d653f440fc35c3592d0a0b330afa5b617481944ea73c5e3 implied_receiver
