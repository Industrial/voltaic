# voltaic 2 signature sidecar — generated, do not edit
expr_from_tokens : &[Token] -> Span -> &mut crate::unit::UnitTable -> &mut Vec<crate::label::LabelUse> -> Result<Expr, ParseError> ! fail ParseError + mut ? + mut p @ tokens shared, span owned, units shared, labels shared
flush_word : &mut String -> &mut String -> &str -> &str -> () @ out shared, word shared, var shared, subject shared
inline_rust : &mut Parser -> Vec<Trivia> -> usize -> Result<InlineRust, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned
is_word : char -> bool @ ch shared
member_name : &mut Parser -> &str -> Result<Ident, ParseError> ! fail ParseError @ p shared, message shared
reserved_word : &mut Parser -> ParseError @ p shared
rust_hatch : &mut Parser -> Result<(String, Span), ParseError> ! fail ParseError @ p shared
rust_string_body : &str -> String @ text shared
scan_run : &[Stmt] -> bool -> &mut Vec<ParseError> -> () ! diverge @ stmts shared, in_tail shared, problems shared
substitute_var : &mut Signature -> &str -> &str -> () ! mut ret + mut ty @ sig shared, var shared, subject shared
token_text : &TokenKind -> String @ kind shared
unbrace : &str -> String @ raw shared
names_given : &Parser -> bool @ p shared
reserved_given : &Parser -> ParseError @ p shared
