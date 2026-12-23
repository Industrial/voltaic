# voltaic 2 signature sidecar — generated, do not edit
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
