# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:64df2a75df9ab44573b1403672762f498ff44060ddf3d906cb16a19b9ca740f9 skip_rust_string
hash vh1:a5b686a159fecf8c06f410537f2a0d90aedf67e44dbc6e1293493c85ac22458f skip_rust_quote
hash vh1:b1f8662fd0320ef78b8b5100384de311fe1696b3d79d8d073a2718d15e5f59b2 skip_rust_block_comment
hash vh1:68802ccddc9eb1e5d261873a522e6eb0a948b70f9312646bf7009a5deb8864ea skip_rust_word
hash vh1:b09632d34d87feecce39ee39bf5b01b876504f8f2d5cc9fbce23c4010dd751b9 scan_string
hash vh1:1174649f6bd9ae38607c25f564ee435fd678f7ca320be280dea47645ae57fac1 split_parts
hash vh1:1e11e77018bb8bf9d33bc82bfe21bed9481c718b9db6a626af261a39d5f65248 skip_interpolation
hash vh1:1f617c23b53fc9773a2ab3920100cd3b4b487b1afdc91d0a62e96c5f78b0725c split_format_spec
hash vh1:2d8172826b4ec4056f441213b597d074400c0715ed7ba67cd568109898eff2d4 rust_style_spec
hash vh1:ac9b0b1b3af97536c80fe1187250bbb75e6987878616f0d126a5b7bb3e32d4a5 trim_comment
hash vh1:628b3eeff355f86f92cba78372bf17938059886fc9c343bf001f9761611e436c verbatim_triple
hash vh1:8cd4fe0818ce5216902e3e11e33364c5a49e3f2450a82554b3d346712eb2fda2 dedent_triple_body
hash vh1:a9df1c173b951c7d204b78581aa016c9d01d32611f3abee1a7967b83ca310492 attribute_text
hash vh1:29e21732b134357a209da12b85b62ff4bbade791b75b76a248d5dd4b81499791 attribute_spelling
