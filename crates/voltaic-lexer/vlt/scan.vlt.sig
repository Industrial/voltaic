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
scan_token_tree : &mut Cursor<'_> -> Result<(), LexError> ! fail LexError + mut depth + mut hashes + diverge @ cur shared
skip_rust_string : &mut Cursor<'_> -> usize -> Result<(), LexError> ! fail LexError + diverge @ cur shared, start owned
skip_rust_quote : &mut Cursor<'_> -> () @ cur shared
skip_rust_block_comment : &mut Cursor<'_> -> usize -> Result<(), LexError> ! fail LexError + mut depth + diverge @ cur shared, start owned
skip_rust_word : &mut Cursor<'_> -> usize -> Result<(), LexError> ! fail LexError + mut hashes + diverge @ cur shared, start owned
scan_string : &mut Cursor -> Result<TokenKind, LexError> ! fail LexError + mut depth + mut i + panic + diverge @ cur shared
split_parts : &str -> usize -> Result<Vec<StrPart>, LexError> ! fail LexError + mut depth + mut i + panic + diverge @ body shared, base shared
skip_interpolation : &mut Cursor -> usize -> Result<(usize, usize), LexError> ! fail LexError + mut depth + diverge @ cur shared, base shared
split_format_spec : &str -> (&str, Option<&str>) ! mut depth + mut i + diverge @ body owned
rust_style_spec : &str -> Option<(&str, &str)> ! none @ body shared
trim_comment : &str -> String @ rest shared
verbatim_triple : &str -> Option<String> ! none @ raw shared
dedent_triple_body : &str -> String @ body shared
is_path_char : char -> bool @ c shared
valid_attribute_path : &str -> bool @ path shared
tokenise_attribute : &str -> Option<Vec<String>> ! none + diverge @ tail shared
render_attribute_args : &[String] -> Option<Vec<String>> ! none + mut i + panic + diverge @ toks shared
attribute_text : &str -> Option<String> ! none + mut i + panic + diverge @ body shared
attribute_spelling : &str -> Option<String> ! none + mut i + panic + diverge @ body shared
ASSIGNABLE_OPERATORS : &[&str]
OPERATOR_TABLE : &[(&str, TokenKind)]
