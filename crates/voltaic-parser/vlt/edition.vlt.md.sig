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
hash vh1:ea4fe03bb00b05a708354b0ce6c103f97553a6a6b7a1dc60a91a9e1610649c0c edition_named
hash vh1:1a49af6ff706fa047522230ffe9b0455fb6b482d2eefc44d6e2c9214cf072b80 file_edition
hash vh1:3a479fa38d1176d4d1c76de570106cec656da2aac5869dd067a1399af4dd28c9 edition_differences
hash vh1:642c8ec2f3e7e48294b14b333369c22520f9c818ec96aae3255840e3243bb0fa parse_in
hash vh1:cf95e5a1ab295b6b95da7e2516a56da01af3f5bcb3582643c3569785a4a72a97 parse_in_seeded
