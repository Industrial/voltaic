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
hash vh1:8a32601053ae1d268e4981900a427bd165f0775e938a9ec40520c48159bce6be item_text
hash vh1:ee568961ab982ff9b17d0d414d2ad2c82d04366c9d05a6148fa295056d4f1c01 item_text_led
hash vh1:b5a5a2a1a5092de2037676da26a148757bcbf38b3ca0b907b0b4ac81c64deb33 class_text
hash vh1:5bd137b1a942fbe9e65c5408909cc0b1fdd6dc4a71858bc37f4f438d42526020 clause_head
hash vh1:759a590aff6ae547867379b7397888abf094b3c8ce8f9d1102f0ffad28e78d4a clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:d8523d8db5ee1b3180f5ef73878942c65074926294789de0092ac54a6f7e82a2 guards_text
hash vh1:bb9813501ac34374b41517c39ec9db1b22a0076d0b8158e1cd4ce79ddbb19b00 guard_row
hash vh1:0dfd38f8bad18a9bdd4d8485d4fe6fc9ef70fc712252342de85fd1408b3374cd guard_arm
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:a3ec62a3f36f1b665e19f8e016922e0d3532b486055f305ef5cbf24494131f14 inline_body
hash vh1:2880673ad4cec43812fa5073d9665a5f4ada6be1afbc85cb15d32aab8abb957b const_text
hash vh1:56ec0bcb27e14e1cef7d7e347917441b4375637be41cee19a95db5a2ebc7bf0f constructor_text
hash vh1:50fda312bbfc798d822191cc22720078b2fe91045cf97ba57707d5c4fa1b90df constructor_head
hash vh1:645ea662a2aa5c9755e22125fae7c62c9d3c5a1ee3c4ef8f26b373997e6b1d49 record_lines
hash vh1:7874e9bfaad03a38065dfd96643f5b1e744ff0b680cdcf6c27218b0d109ced48 headless_text
hash vh1:1b386da10cfb410f11ab7a076d13c6597b011b3e3f3f17f868ae4cbb58d94fd2 data_text
hash vh1:09658ab56f802ee45e7cb0498e062a18ead48b8ca4a90375f294d8f01dd3a39d headless
hash vh1:4a03004cd11b5835ca7c837636c612d8cbdda643c05739a756da9d7ab6a407c9 errors_text
hash vh1:b8721c7c025a69207f118223e088ad9b19d28c7f3128f5ff6de9a78d4fa8100c expanded_clauses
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
hash vh1:fd172bac8014fc69bce9d79a65900c8313c30b264122c4da2358bbc60d68064d ladder_equations
hash vh1:97353c770d886a139cf7e77f3eb87e57da05b957a8feae2687773ed6bae26f3f fn_text
hash vh1:e859e3779e671f96cd7c150a64d4b5a3c83f2cc07240e547cc19b619f97f6cbc import_path
hash vh1:dca294485cb663cf4546cbfae733352813a3c3dffb9269e0ae946c9d662c3489 spelled_data
hash vh1:f20dd274302f59115d653f440fc35c3592d0a0b330afa5b617481944ea73c5e3 implied_receiver
