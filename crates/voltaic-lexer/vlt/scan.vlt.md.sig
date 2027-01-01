# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_ident_continue : char -> bool @ c shared
is_ident_start : char -> bool @ c shared
is_superscript : char -> bool @ c owned
scan_byte : &mut Cursor -> Result<TokenKind, LexError> ! fail LexError + panic + diverge @ cur shared
scan_comment : &str -> Option<(TriviaKind, usize)> ! none @ rest shared
scan_cstring : &mut Cursor -> Result<TokenKind, LexError> ! fail LexError + panic + diverge @ cur shared
scan_escape : &mut Cursor -> Result<char, LexError> ! fail LexError @ cur shared
decode : &str -> Result<char, String> ! fail String @ after_backslash shared
scan_number : &mut Cursor -> Result<TokenKind, LexError> ! fail LexError + mut is_float @ cur shared
scan_number_probe : &str -> (TokenKind, usize) ! mut is_float + panic @ src shared
scan_operator : &mut Cursor -> Option<TokenKind> ! none @ cur shared
scan_operator_probe : &str -> (Option<TokenKind>, usize) @ src shared
scan_quote : &mut Cursor -> Result<TokenKind, LexError> ! fail LexError @ cur shared
scan_raw_ident : &mut Cursor -> Result<TokenKind, LexError> ! fail LexError @ cur shared
scan_raw_string : &mut Cursor -> Result<TokenKind, LexError> ! fail LexError + diverge @ cur shared
scan_rust_block : &mut Cursor<'_> -> usize -> Option<String> ! none + mut end + diverge @ cur shared, base shared
scan_token_tree : &mut Cursor<'_> -> Result<(), LexError> ! fail LexError + diverge @ cur shared
ASSIGNABLE_OPERATORS : &[&str]
OPERATOR_TABLE : &[(&str, TokenKind)]
hash vh1:d20184946efad6354ff12f3f60fca09b3001fd3cad1ec8363306f6655d4f333d ASSIGNABLE_OPERATORS
hash vh1:51ca5b7f4aecb6f8eed837b1d1dc176fddb100643686c8bb3244052074e7139f is_ident_continue
hash vh1:a3361e7ef39afef468fb367e770c3e597f369306a7ccb1b506e1438c213446ec is_ident_start
hash vh1:ba697a5e6ee2c2ee3644fabba47a8eb0774892cea23a686f3d027a8768ef5944 is_superscript
hash vh1:acb9696e14c88a7d11d993065133703040c649dac74200e0635f9ed1d95ce8c4 OPERATOR_TABLE
hash vh1:87466a147d699e8fa8abd346df6a9047e2fae6e60ff9bfb9d7787ae1892cc7eb scan_byte
hash vh1:07962b77cb4d450020fb74a8359116c9b486c9bffd5dbb6715cca0d5a1520af1 scan_comment
hash vh1:cea4802fd5b384e1113dadc9e51c7ccde295ea86b103e8d86172e4203b23e12f scan_cstring
hash vh1:8682356b6688102efe1c6f63440d6afcc6105da2a04f72b96e22ba837a46a23c scan_escape
hash vh1:9afa8308a92e21718238137e722c194738db94ab0c3d3a9a107d3d4f77a12ee9 scan_number
hash vh1:2613964bafc9105a47a85b48d79e46150fc8e4c06816f531fbb0669c4eb83f67 scan_operator
hash vh1:2730e830b6a005c1f1c4ee90c018398c5ba7b00046bbdf53d745308f70a52f42 scan_quote
hash vh1:ca79436eabed77f5c65cb372b7b5953038993a15b5180b6ff287831c20037368 scan_raw_ident
hash vh1:5d060649d8eb1086257f138967b583c7442dc24ad44f367a01e300592d19ee9b scan_raw_string
hash vh1:b59f83ef59e8f33877016e5da3b6e19465c54ac58dd760a801e3b06e308b0988 scan_rust_block
hash vh1:3c4afc676357bf9e210985ad6d94ed77aa8ec7b222d2b1a65122541265583787 scan_token_tree
