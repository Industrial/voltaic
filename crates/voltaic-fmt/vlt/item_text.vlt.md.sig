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
hash vh1:7278436c5b60932a762e3684de9f29412caff86fe89d5852110522104ed01f49 item_text
hash vh1:a0bbc4a0b7e3275feaf37270f85f89d44b56f0a760511b1ccb8e6ae1cd469cb1 item_text_led
hash vh1:b6dbe7f98076ca03ec675e046ad4a49c5eeee3cbfd70a212bfec723392f050cb class_text
hash vh1:9320e89448bc163acfdf77c8067ead187ca736cec81de7b3b030aab87222866d clause_head
hash vh1:331567b5939608ca9a3e96f10acfa72ccc48ad89054589cf16c60b6a75dbe861 clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:f6a8b01972156588e053c87fa8bf06cc0f850d64d04f02cdffd8f8b3b00d34aa guards_text
hash vh1:f123202736df598910fe9a1039522243512d52b01f2fc3c79b74f9e310508c3f guard_row
hash vh1:580dc99f7ab30548a516c1ddb8c48b915fd7532556c1f976f73fb8f2f88d5fdd guard_arm
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:7f6663dc61b5d563f0c93ab827b886131164de03bf6f3af97a74302bf90344e1 inline_body
hash vh1:19355dc681dbb60dd73ba9d9e7ea2427a0273e009d4d0b549639f3be321fed64 const_text
hash vh1:c1bdfc786a6a79152d0bd4b70bfc369852c531d256f6c6844ca5ef2a64e1d899 constructor_text
hash vh1:8d8cabc66f24e68aae997721b28fcbeb74bd1478da0da451dfcdfe8d5598c5ff constructor_head
hash vh1:825d82e0427d8829c7874839b6a5b3a34c8da3d6ec35172ec2f9b4b19b3ecc02 record_lines
hash vh1:d02895f0d8b8b0d60901c885235596a6388039c3de93b668f0605178a658c401 headless_text
hash vh1:81cee54d1e9c918b885f1117b1dc5df766b82ba1ef07d2b3e3335a8a859f1033 data_text
hash vh1:09658ab56f802ee45e7cb0498e062a18ead48b8ca4a90375f294d8f01dd3a39d headless
hash vh1:4a03004cd11b5835ca7c837636c612d8cbdda643c05739a756da9d7ab6a407c9 errors_text
hash vh1:6d052c0e3be1f88e873fee217104feaff80d09dd7eb212ce2a19e379f6ee5578 expanded_clauses
hash vh1:2eeede5a1bea7b0c3d143db8f53b752ee0376312acd9d7e112aaea78a07930f0 test_of
hash vh1:8e7e2b68510c80d3684a22a742a49bfbce2df39209ebdd79f420da660dc57e3e named_test
hash vh1:cabb2cd02b9779d54e7539f79c16c46ca59ef78688f19f78da847a687a44566a binds
hash vh1:4c97ee31724f2ccace3f66bf37c9e257e60bd6e8a1d423977b03d6e92d9c9372 words
hash vh1:cdb0a8c5b0c4471805b9471f9f874f0589ca8df4a578ee042b3191888d1a434b word_char
hash vh1:9adb94df732159cbdb9a49b6b292c8493f85a958b14538fe188fdc3bb8a1b197 mentions
hash vh1:330a70cf918282f4f51816ec593c3395555f366917f4bf196c7df31143fa9be8 unused_binding
hash vh1:19f6d01cb2476b49ca77a2ae9317bc62c070c9f807abd816342fd245d6a7ce10 is_wildcard
hash vh1:412f631f08cb6850d1652652d53c87a4e1e65905f9260b9c80dfa09bf7a405e0 is_ident
hash vh1:dd4c3dbb16ff75b8abf61e53b275870d575078bed39e8668e7361a0bde5b338b clause_rows
hash vh1:344e7638fbe11f97f6326ce454a2b95aec0e49ebc66555970e78485235cd2c86 ladder_equations
hash vh1:8c8de9217f83bf71b945296365e16a30d1b3c13364e5a34abbe580eeeaa55431 fn_text
hash vh1:e859e3779e671f96cd7c150a64d4b5a3c83f2cc07240e547cc19b619f97f6cbc import_path
hash vh1:dca294485cb663cf4546cbfae733352813a3c3dffb9269e0ae946c9d662c3489 spelled_data
hash vh1:f20dd274302f59115d653f440fc35c3592d0a0b330afa5b617481944ea73c5e3 implied_receiver
