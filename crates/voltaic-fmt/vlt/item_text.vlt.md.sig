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
hash vh1:0936111d8d5c88777e8ea0ab0910bee448c2ddd520c183589076261bbd6b5799 item_text
hash vh1:54f8a5d1f5c59a5fa0536deff1e86945f754abf3dc6735c79508775ca898be91 item_text_led
hash vh1:149ce2d10b4a7e9b7c468d34d49f9757314dba96c64710cf66ff2629ff51b00b class_text
hash vh1:2af95186a52ce21bf0faf7aa8d3fdc6ac2b710ae5940cd841592844dbe7f6099 clause_head
hash vh1:d36cdafa9a21b004c0094416324429376cd114dbc7953a2241236cebe67f9160 clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:471b09dd2ec679c2818b65db49b3628c649e024a5797cf6bd170457c7061626e guards_text
hash vh1:6603f0f48321e65f2cff943c8efdb32b5854eae3d62484626f94f6423cf8122d guard_row
hash vh1:d854f0e394a96c8a8f0a7f7f81fd0c8cd34c5a76c1e410b31960dd00ed355a53 guard_arm
hash vh1:5c8f04b08954e1aa3cf34e4628e6025b7fca5eda8a758f471a25cb3e731b4367 broken_record
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:a4f8ce05881b368303d2be541b9423efe8c10af09e008bb23f3f8fed599f6b06 inline_body
hash vh1:44b60528d0b9d97f72ceacfac4ad631f4d105f82300751c1caca0a444e6583d5 const_text
hash vh1:47dbce8c236d3030a6c7079e265c86d0ff18f8083f688366bdade341b5436988 constructor_text
hash vh1:a926a346594bcda248fa4013669c8a09258e02a48da30184193e3c20ea235c0f constructor_head
hash vh1:94dd698ffcdbf37d0b28903238b908eeeddc20edfc79b0c047dea917c87dfa00 record_lines
hash vh1:1d0ed7f9d4850999ff2a339f597bbc77c8b9de5b399dc233fd836d5a67e0c541 headless_text
hash vh1:7710e74bf9dc9f6e9069a37a865cc73e9daac4c7579c528146c1af0b698406a0 data_text
hash vh1:a93acfacd1b6129a0360fded83047304211d7ec48686973342e12070ce992845 headless
hash vh1:624ce384d1a317715a11c18489d8872d435af95de67ab34b768d6718b8ed9c08 errors_text
hash vh1:af28d3fee144be79109d4544a751e92f31faa1a976f76e9c5b7d88350dbbdc75 expanded_clauses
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
hash vh1:662050bf81414c2f4c3adc3e2fd6ed3551c807b8001f2b33acf91ea2251e0222 ladder_equations
hash vh1:e4ec26772e1e33228b91bf671412b90a5240a7039b205aa8ee944d39cccdccc2 fn_text
hash vh1:cfab3e2a806d114a780dde6e50deebcd6af2731d0a98b5be772f717688d626c0 import_path
hash vh1:0289566d1febf076e8bdd8b78f002f43e940e56c13647aaad134332c0722bf3a spelled_data
hash vh1:47e742f6397df9bcd2e34096e365ee83b61d0f2baaaed0c0d70494b265076de3 implied_receiver
