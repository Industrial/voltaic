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
hash vh1:1a2cf7295e693945160504d4e88a18b1722dba686cb4c31766cc6efe2ea8fb74 item_text
hash vh1:76aff16e994c30d14e9d7b6fa69864dab7ef7f76c64bb04edb66a4c193ea51f6 item_text_led
hash vh1:a987bdcfd5b0223982d8f05d7f36b45b90d31f37ffa44a8f0f720fc08c279212 class_text
hash vh1:b9f2313dba07a4009c5c2de35c0493d8f9215745121d17ab65ae3392ff337836 clause_head
hash vh1:f8521aeb8297dae89e7365099de5ab514e32ee4ec22e9e8bacfab924a76cc7bf clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:66eac3699dd5facec0cfe7e667ea8f99141cf456624be2f22f7d73ff4b7ce720 guards_text
hash vh1:27e8c68643d1e2549a0c2facc08f7f0b667b5257e2502db7c63b682dbc8430cd guard_row
hash vh1:a3d9f50bab4803c1f6dd5e0ddf08d462837605d705d27a474992db6058e269a5 guard_arm
hash vh1:505861187c59295e10cc9355d12bcd46248b9ecfc92eaa6a25e08b4789bf2fba broken_record
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:2b9c12ebac13c9b56f78c4a49192c1d94561c36a6c11725772b0eee95e00a7a9 inline_body
hash vh1:cf9ce7de9734bd4450737759cc34ae56d9cb7c2bd86116e701a11ac71a7c09d9 const_text
hash vh1:47dbce8c236d3030a6c7079e265c86d0ff18f8083f688366bdade341b5436988 constructor_text
hash vh1:a926a346594bcda248fa4013669c8a09258e02a48da30184193e3c20ea235c0f constructor_head
hash vh1:94dd698ffcdbf37d0b28903238b908eeeddc20edfc79b0c047dea917c87dfa00 record_lines
hash vh1:1d0ed7f9d4850999ff2a339f597bbc77c8b9de5b399dc233fd836d5a67e0c541 headless_text
hash vh1:764585e56c07fe642eaf3fa4dfb4477d0c672319e215588323533223c5da2001 data_text
hash vh1:a93acfacd1b6129a0360fded83047304211d7ec48686973342e12070ce992845 headless
hash vh1:624ce384d1a317715a11c18489d8872d435af95de67ab34b768d6718b8ed9c08 errors_text
hash vh1:c60f2c7239c16f1628b248b62057acb9d7b1b9a5a6a058823381b7da60867b80 expanded_clauses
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
hash vh1:11fa84fc6a64633509ad24a5526d2b27dc3d89576b2ec947a22f04723b5aa04d ladder_equations
hash vh1:b1ed720ab5c81fcd18e770433bc9dd561d24a99e4acaa93e1e5cdbf591e39f29 fn_text
hash vh1:cfab3e2a806d114a780dde6e50deebcd6af2731d0a98b5be772f717688d626c0 import_path
hash vh1:0289566d1febf076e8bdd8b78f002f43e940e56c13647aaad134332c0722bf3a spelled_data
hash vh1:47e742f6397df9bcd2e34096e365ee83b61d0f2baaaed0c0d70494b265076de3 implied_receiver
