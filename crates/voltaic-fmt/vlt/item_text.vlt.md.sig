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
hash vh1:4f88c20c9564d69c524480b9186a17401a3ee911293a0536370e9b729fe98a5c item_text
hash vh1:f2c60a75d2340ee69f0df997b1f13e6854f869eea09aedbbe1ed1310e63edb5e item_text_led
hash vh1:fca3a450b17faeb771d5f151dce7598e683563e35d8c4e5442752be09b32026c class_text
hash vh1:2d8561dda7b42b64469154e6acae06da1eaba788c87979f2f355ce453a5dab10 clause_head
hash vh1:bff62390406e3ec25db19696c1d55b03151ed95b7c77687a963651cd35cab768 clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:4af82af657312f1c9f6f6734d26d780d894c370d0263532a6557f467e85f731c guards_text
hash vh1:d943fceec20b3748c14a510299e2115a94d755385b372993a73a6db3807b8660 guard_row
hash vh1:c05bc757db7a4f36290840375bd784c2653d2e900f5219f8113672534c51fdb7 guard_arm
hash vh1:f600f7a25723201afcee4088f6768acdcd98ae6a3b591cc5cd9a3c19d90871a2 broken_record
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:f723ba26d747ca7f272b08327e9ddceee6651411df9b150dadd024f7196622d5 inline_body
hash vh1:d01bc615cb42943f557ccc019c57946cb5161cf42d55b7c5081db8b013139a08 const_text
hash vh1:47dbce8c236d3030a6c7079e265c86d0ff18f8083f688366bdade341b5436988 constructor_text
hash vh1:a926a346594bcda248fa4013669c8a09258e02a48da30184193e3c20ea235c0f constructor_head
hash vh1:94dd698ffcdbf37d0b28903238b908eeeddc20edfc79b0c047dea917c87dfa00 record_lines
hash vh1:1d0ed7f9d4850999ff2a339f597bbc77c8b9de5b399dc233fd836d5a67e0c541 headless_text
hash vh1:b6b5df374b265e26ac8332d8a4fcaa5e00d52f3c789319d7c40ac430dfa8a327 data_text
hash vh1:a93acfacd1b6129a0360fded83047304211d7ec48686973342e12070ce992845 headless
hash vh1:624ce384d1a317715a11c18489d8872d435af95de67ab34b768d6718b8ed9c08 errors_text
hash vh1:446b93ffa76afc60db8169bda0c7fe58c02f3b629e601e2d2bef83e8e8426232 expanded_clauses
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
hash vh1:e262024f58d739be4e57bdd314d6dc936ed357a44f5f637063f3159d7269c50b ladder_equations
hash vh1:05b5a4b5173e3c538a9dba383dd6a8e5619b3b1bf3334aedb269a0335a5b5255 fn_text
hash vh1:cfab3e2a806d114a780dde6e50deebcd6af2731d0a98b5be772f717688d626c0 import_path
hash vh1:0289566d1febf076e8bdd8b78f002f43e940e56c13647aaad134332c0722bf3a spelled_data
hash vh1:47e742f6397df9bcd2e34096e365ee83b61d0f2baaaed0c0d70494b265076de3 implied_receiver
