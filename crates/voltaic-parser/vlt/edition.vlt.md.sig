# voltaic interface 1.0 — generated, do not edit
edition 4.0
test_edition_allowed : bool ! io
edition_named : &str -> Span -> Result<Edition, ParseError> ! fail ParseError + io @ name shared, span owned
readable : String
is_release_name : &str -> bool @ name shared
file_edition : &[Token] -> Edition -> Result<Edition, Vec<ParseError>> ! fail Vec<ParseError> + io + mut found + mut index + diverge @ toks shared, fallback owned
edition_differences : &[Token] -> Edition -> Vec<ParseError> ! diverge @ toks shared, edition shared
parse_in : &str -> Edition -> Result<Program, ParseFailure> ! fail ParseFailure + io + mut found + mut index + diverge @ src shared, fallback shared
parse_in_seeded : &str -> Edition -> &[(String, voltaic_ast::Dimension)] -> Result<Program, ParseFailure> ! fail ParseFailure + io + mut found + mut index + diverge @ src shared, fallback shared, seeds shared
hash vh1:8d08c0c470fc4baaa3205d2ac27b44d9f6d2119da0fb415bd26d8f9d7845274f test_edition_allowed
hash vh1:426a96ab7ca3dec3f09416e949418e24c9a4e48ddf8dbd8dab650c1c74fbff43 edition_named
hash vh1:d41add0c5cb169e739180c3c3fde5ce68c8b7533b11aa5ddb10baa0806b1b9ca file_edition
hash vh1:7b4f6035811d46a9f86d4287dbec6c0973f14a0da480eef0d6065e4c3ea4d778 edition_differences
hash vh1:c1fa098ea944a9edb10ea76b20ccc27a7e7cad8547c60d944a80f24625b4290a parse_in
hash vh1:0f14f56a33d61ffec536570616e096d6c9f95f3cd8ef9be3e3aad22a0ebd5ff3 parse_in_seeded
