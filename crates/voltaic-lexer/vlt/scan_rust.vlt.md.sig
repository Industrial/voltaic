# voltaic 2 signature sidecar — generated, do not edit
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
