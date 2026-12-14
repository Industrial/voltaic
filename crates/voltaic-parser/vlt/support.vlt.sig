# voltaic 2 signature sidecar — generated, do not edit
expected : impl Into<String> -> Span -> ParseError @ message shared, span owned
r#with : Code -> impl Into<String> -> Span -> ParseError @ code owned, message shared, span owned
with_help : Code -> impl Into<String> -> impl Into<String> -> Span -> ParseError @ code owned, message shared, help shared, span owned
nesting_depth : &[Token] -> usize ! mut deepest + mut depth @ toks shared
reserved_prefix_uses : &[Token] -> Vec<ParseError> @ toks shared
names_self : &Token -> bool @ token shared
retired_self_uses : &[Token] -> Vec<ParseError> ! mut importing + mut index + diverge @ toks shared
self_keyworded : &[Token] -> Vec<Token> ! mut shown + diverge @ toks shared
self_keyworded_parts : &[StrPart] -> Vec<StrPart> ! mut shown + diverge @ parts shared
above_bitor : u8 ! panic + diverge
binary_power : &TokenKind -> Option<(BinaryOp, u8, u8)> ! none + panic + diverge @ kind shared
power : TokenKind -> u8 ! none + panic + diverge @ kind shared
parse_source_legacy : &str -> Result<Program, ParseFailure> ! fail ParseFailure + mut shown + diverge @ src shared
parse_source_accepting_self : &str -> Result<Program, ParseFailure> ! fail ParseFailure + mut shown + diverge @ src shared
parse_source : &str -> Result<Program, ParseFailure> ! fail ParseFailure @ src shared
MAX_NESTING : usize
PREFIX_POWER : u8
ParseError.code field
ParseError.message field
ParseError.span field
ParseError.help field
ParseError.expected method
ParseError.r#with method
ParseError.with_help method
ParseFailure.0 field
