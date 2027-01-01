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
hash vh1:154507650f48ccdde1963025b07d88c05a067881e8122d60de370f0bcba6d54b item_text
hash vh1:ad0896e3ecb263985c178ac3f93f089280436f2691b855a5e6fbf02455dfc429 item_text_led
hash vh1:7bd7d652b279e932d7d0f9803430ac175b2b52b11965d2a4ab3f9c2b4eaa0881 class_text
hash vh1:cdb8b0b5f18383a77cbb5191ee1bb621dad5e172eab283b34f844da78da1edde clause_head
hash vh1:8c5ab64a6c0349c92ee1599deab71465a442c0c162d33ea2984a2e81f51e496a clause_text
hash vh1:ffb09931c88fd711769ebbe95596031052c9ce67ed085d321f8bba216ce9fb8a on_the_eq_line
hash vh1:76e405d5b8a7505b13dc92b068d82601a7b724166deefc7926eb7c539f44602e opens_a_block
hash vh1:acf0778f6b058649b94727e84b5977d91e99845a638828901dec7bc90e42fdf6 guards_text
hash vh1:6cdd764c12cbd4f9925bfd7fe39c1ced4d29a92d0bf8b93572bdaee9cd5f7636 guard_row
hash vh1:d77c1ebed801bc0e7e7b019714b529da014b4fc4a4040a38aee8e74692b076fb guard_arm
hash vh1:8aba752c34cba505dbc6a7d60f93aeea36c464ca52816ce40d23026c3d2f5ec7 broken_record
hash vh1:4ac12e6eb86157733eff5d8b5039a164ce812907b33b97992651d1609c42d3a9 bare_block
hash vh1:6997d613ea39eb1a1d80fa1034a284aed203cf178f318a9867fb17fcaf3181aa inline_body
hash vh1:998f00d473e96ac23ff73af358d096f76bffea995f0eef0ceceb8acdb8a311a6 const_text
hash vh1:4b2d45ecc08f21ec2e1cd9907c2404d7abd3689f918b22cb787847c9875f3c21 constructor_text
hash vh1:985ec38305fb16b037edb8660c19c3cfebef70be03017b2159c3d24c852aebb8 constructor_head
hash vh1:d1325156d4b2b5c28765a262608a3d133534c9ef2f6f00af745f9c15f763d25c record_lines
hash vh1:4ab9b7044e915fb77ed24a6e0795d2fa70af3fadd40557bc6c6df016b5b370b6 headless_text
hash vh1:c0148703879d63592177dd91b820ae99d1b25e16d24d2d7ca265cdf618f57808 data_text
hash vh1:a93acfacd1b6129a0360fded83047304211d7ec48686973342e12070ce992845 headless
hash vh1:1dc35c1e60ad929909c024bf9c0e4d0bca28aa16b4c591f9b49961226120530d errors_text
hash vh1:c3a8c9aefb7df2a91520532f0484c9ecdacf6e06b4816f5f29215f8ee111d28d expanded_clauses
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
hash vh1:f0496c12f2a1052a800e46c707a43b7fa6ad413008b94513461946e0463ffd55 ladder_equations
hash vh1:331e37bb43a969bf3518a9022d7fd8dfb45c249bf0ac8fe77ea5357307c71a19 fn_text
hash vh1:cfab3e2a806d114a780dde6e50deebcd6af2731d0a98b5be772f717688d626c0 import_path
hash vh1:0289566d1febf076e8bdd8b78f002f43e940e56c13647aaad134332c0722bf3a spelled_data
hash vh1:47e742f6397df9bcd2e34096e365ee83b61d0f2baaaed0c0d70494b265076de3 implied_receiver
