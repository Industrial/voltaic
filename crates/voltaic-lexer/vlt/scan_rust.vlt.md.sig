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
hash vh1:f9eff501cbe596f28ca7107a853cb440961044c7669b00bb8510bea258f0bf33 skip_rust_string
hash vh1:c5fc764551d7a38c1d14c64fc685cb489ed72a1f53932ec51c26466023d2ac3e skip_rust_quote
hash vh1:a3b2b87fcd7df648fd24015b53643c491b1a16fc93b22033ed33560188a4c164 skip_rust_block_comment
hash vh1:bac374294a3a3fc483be93058b36813ca10f488f8ca1506b8d308dced3907b6d skip_rust_word
hash vh1:dc5cec8c75f88e766327a1c344496373b17fbba41ddd7df827a257abd86b754f scan_string
hash vh1:763d1850acea28034cbab60738137491ab7382b81187ff591d09d9009571ef5f split_parts
hash vh1:7754372c4479222da5c8e077b67b6f572f32247496918ffeb028e425c11e9cbf skip_interpolation
hash vh1:afc4a304d8fc1d2ec6fc0e62c7b65b1fa9c9694fbbe96514e8d208553124b6a0 split_format_spec
hash vh1:2d8172826b4ec4056f441213b597d074400c0715ed7ba67cd568109898eff2d4 rust_style_spec
hash vh1:ac9b0b1b3af97536c80fe1187250bbb75e6987878616f0d126a5b7bb3e32d4a5 trim_comment
hash vh1:628b3eeff355f86f92cba78372bf17938059886fc9c343bf001f9761611e436c verbatim_triple
hash vh1:8cd4fe0818ce5216902e3e11e33364c5a49e3f2450a82554b3d346712eb2fda2 dedent_triple_body
hash vh1:a12f37da8c2d3835c773dc87c5f3e2fad2d6135f28523e1e376bddad9f057b58 attribute_text
hash vh1:bef073a48cc1475c849de8dd4d87684ce87042a2c978e4c6aa919b28c894530d attribute_spelling
