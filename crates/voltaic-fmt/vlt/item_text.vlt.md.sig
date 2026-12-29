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
hash vh1:a9667ba3cc1c96493b7e43dc68f85d7ca3a3cc58ccccbef78b95a478cecf6ee6 item_text
hash vh1:c111aab924a1db6b0f9a1c6371752d2edba575bf8cb3225d9392e40c9e401c1d item_text_led
hash vh1:881837532cde8fd9c86cf01a7967a0fff9b49336e1ddb90853dff188db6f12d7 class_text
hash vh1:5ddae5107757a10532c4fda1ed46c2afe8641db863fcd859218bc70b6194a032 clause_head
hash vh1:cd589acdcc7bb3f3bd0a61c69fe80c48634d9cd12a299fc328ff970c557f257a clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:bbe4970feb00da53341e8d2db5720582bd889c87cb8d79b91dcb5b779e574221 guards_text
hash vh1:dbbb0e8ab807784c6a45fa00035ca2519f6333c4f685650e987683f185ce8417 guard_row
hash vh1:2f555cf810f1a32831a93811575092fd4aba7012bebc9a5f05b266d2880c54f1 guard_arm
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:face95bd91b8f3aef2b820c7af055155deec362881877d5e181f3ea7573cb690 inline_body
hash vh1:4fb69827d515517e7fbb7b6a9cda1fbb8d14d52303706588b4c350cd93241713 const_text
hash vh1:56ec0bcb27e14e1cef7d7e347917441b4375637be41cee19a95db5a2ebc7bf0f constructor_text
hash vh1:50fda312bbfc798d822191cc22720078b2fe91045cf97ba57707d5c4fa1b90df constructor_head
hash vh1:645ea662a2aa5c9755e22125fae7c62c9d3c5a1ee3c4ef8f26b373997e6b1d49 record_lines
hash vh1:7874e9bfaad03a38065dfd96643f5b1e744ff0b680cdcf6c27218b0d109ced48 headless_text
hash vh1:00306303d5d5f4164c99292cb770ebe24ce9f63f231867affe23f79c6297b20d data_text
hash vh1:09658ab56f802ee45e7cb0498e062a18ead48b8ca4a90375f294d8f01dd3a39d headless
hash vh1:4a03004cd11b5835ca7c837636c612d8cbdda643c05739a756da9d7ab6a407c9 errors_text
hash vh1:e788f524dcad613fccdb2b4314865adb7944a6991089f7acc480b662096b7fca expanded_clauses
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
hash vh1:27c4e70f0fb4db4a2c3bba0412b491c6f05d90efaf7f67d03f4360af24bce1c1 ladder_equations
hash vh1:6f159a42db8cf50f15f2b16034c46bf85ac94018db5d6ab3fa1bb97ab44f3651 fn_text
hash vh1:e859e3779e671f96cd7c150a64d4b5a3c83f2cc07240e547cc19b619f97f6cbc import_path
hash vh1:dca294485cb663cf4546cbfae733352813a3c3dffb9269e0ae946c9d662c3489 spelled_data
hash vh1:f20dd274302f59115d653f440fc35c3592d0a0b330afa5b617481944ea73c5e3 implied_receiver
