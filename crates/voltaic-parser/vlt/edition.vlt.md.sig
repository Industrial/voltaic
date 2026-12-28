# voltaic 2 signature sidecar — generated, do not edit
test_edition_allowed : bool ! io
edition_named : &str -> Span -> Result<Edition, ParseError> ! fail ParseError + io @ name shared, span owned
readable : String
is_release_name : &str -> bool @ name shared
file_edition : &[Token] -> Edition -> Result<Edition, Vec<ParseError>> ! fail Vec<ParseError> + io + mut found + mut index + diverge @ toks shared, fallback owned
edition_differences : &[Token] -> Edition -> Vec<ParseError> ! diverge @ toks shared, edition shared
parse_in : &str -> Edition -> Result<Program, ParseFailure> ! fail ParseFailure + io + mut found + mut index + diverge @ src shared, fallback shared
