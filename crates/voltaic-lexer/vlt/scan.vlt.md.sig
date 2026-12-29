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
hash vh1:65dc0fe1dcd1b28275c1dcaae369559dbe9863b69585e33e58ca74d92f3703a9 OPERATOR_TABLE
hash vh1:d867754629068e2d4c65c9702f179d776ab1fa84db289766c3ffe7926719775e scan_byte
hash vh1:a67d034098ad3481d799a02ee4c7e244321155642a967239e1685a7025c2ea05 scan_comment
hash vh1:d586d9cecf64f7e398d9e844dae08ce2643eac32d687c6246702f72347d0f450 scan_cstring
hash vh1:9cebd15acb915a20fbb701334e98af92195e62eda0f10b935cbcb4711498125c scan_escape
hash vh1:6860f99fae4887f60b37c6e7a6c7602f31dfd014348b0278d62f5593cb3870fe scan_number
hash vh1:4e52f49b2f0fbd6ba5a1513adf52497fe55b69a0e57f990930e1d0d06efaf2b0 scan_operator
hash vh1:ac4b62c2e4c88a114ef3daf5bd767931ea46d4fe1fbf9b4fe00431d4816aae95 scan_quote
hash vh1:ca79436eabed77f5c65cb372b7b5953038993a15b5180b6ff287831c20037368 scan_raw_ident
hash vh1:60a2c5f0b06cff629982ad0425a4dcef522387cbe467309002758fb14626b1eb scan_raw_string
hash vh1:baa0e696a73894846f393418cf703a5ef666e8ca8f568346f09ad223d11c5c86 scan_rust_block
hash vh1:752bcda44f239f95d0213700e147d53cb0914cc7ad73f8fb5bd072ce5d3c587f scan_token_tree
