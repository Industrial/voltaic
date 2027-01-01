# voltaic interface 1.0 — generated, do not edit
edition 4.0
expected : impl Into<String> -> Span -> ParseError @ message shared, span owned
r#with : Code -> impl Into<String> -> Span -> ParseError @ code owned, message shared, span owned
with_help : Code -> impl Into<String> -> impl Into<String> -> Span -> ParseError @ code owned, message shared, help shared, span owned
nesting_depth : &[Token] -> usize ! mut deepest + mut depth @ toks shared
reserved_prefix_uses : &[Token] -> Vec<ParseError> @ toks shared
names_self : &Token -> bool @ token shared
retired_self_uses : &[Token] -> Vec<ParseError> ! mut importing + mut index + diverge @ toks shared
self_keyworded : &[Token] -> Vec<Token> ! mut shown + diverge @ toks shared
self_keyworded_parts : &[StrPart] -> Vec<StrPart> ! mut shown + diverge @ parts shared
contextual_keywords : &[Token] -> Vec<Token> ! mut at + mut depth + mut shown + diverge @ toks shared
contextual_parts : &[StrPart] -> Vec<StrPart> ! mut at + mut depth + mut shown + diverge @ parts shared
reads_as_keyword : Keyword -> Option<&Token> -> Option<&Token> -> Option<&Token> -> bool -> bool @ word shared, before owned, after owned, beyond owned, margin shared
unsafe_construct : Option<&Token> -> Option<&Token> -> Option<&Token> -> bool @ before shared, after shared, beyond shared
type_follows : &Token -> bool @ b shared
ascribes : &Token -> bool @ b shared
begins_a_bound : &Token -> bool @ n shared
spelled : &Token -> &[&str] -> bool @ t shared, words shared
declaration_word : Keyword -> bool @ word shared
heads_a_declaration : &Token -> bool @ b shared
ends_an_operand : &TokenKind -> bool @ kind shared
ends_a_name : Keyword -> &Token -> bool @ word shared, n shared
above_bitor : u8 ! panic
binary_power : &TokenKind -> Option<(BinaryOp, u8, u8)> ! none @ kind shared
power : TokenKind -> u8 ! panic @ kind shared
word_as_name : Keyword -> Span -> ParseError @ word shared, span owned
word_named : &[Token] -> ParseError -> ParseError @ toks shared, e owned
contextual_at : &[Token] -> usize -> Option<(Keyword, Span)> ! none @ toks shared, i shared
contextual_word : &Token -> Option<Keyword> ! none @ token shared
parse : &[Token] -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut at + mut deepest + mut depth + mut importing + mut index + mut parser + mut shown + diverge @ toks shared, src_len shared
parse_seeded : &[Token] -> usize -> &[(String, voltaic_ast::Dimension)] -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut at + mut deepest + mut depth + mut importing + mut index + mut parser + mut shown + diverge @ toks shared, src_len shared, seeds shared
parse_legacy : &[Token] -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut at + mut depth + mut parser + mut shown + diverge @ toks shared, src_len shared
parse_source_legacy : &str -> Result<Program, ParseFailure> ! fail ParseFailure + mut at + mut depth + mut parser + mut shown + diverge @ src shared
parse_source_accepting_self : &str -> Result<Program, ParseFailure> ! fail ParseFailure + mut at + mut deepest + mut depth + mut importing + mut index + mut parser + mut shown + diverge @ src shared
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
ParseFailure.Lex variant 1
ParseFailure.Parse variant 1
hash vh1:957d2fe9d2a5f59cc4a9be0fe3567d5d2c673a9e189e1c65fbe34672d145c2d1 ParseError
hash vh1:83207afa2f7ac6f2047cc3ee30ae3c54ab74f433a42e1560688ef83f3a24bb8a ParseError::expected
hash vh1:d6f35c1a576e53f4a51a74a8eeb3f8bfd7f16287925a1390e568723d58fc2893 ParseError::r#with
hash vh1:b690b6d08543b2ccd0950e149075ed0f0d74e883d389386769975261c0555417 ParseError::with_help
hash vh1:b8ea8ee7fc3b55645108efffb812139ec12f3518a8a506f103e4c765446a5a99 ParseFailure
hash vh1:35f7f32a125e67dfdde7915085da16502ee61438168ef225c4e59d169be72f4a MAX_NESTING
hash vh1:7e0c569f9b929394b3384e6b577ba87d9dc08d2b2bdd49b663d8afad205163cc nesting_depth
hash vh1:cfffadeb1e9f9acb0c8e91fc4ff6a649738026dc0786e27548cfe256affe9225 reserved_prefix_uses
hash vh1:0531c16ac17bca4174339f6a5ae1d29d808e1df1cb4f9c7c76ee00ddfceb9ab0 names_self
hash vh1:74e504dc1eea83ec7a077490dcf8333865e22777edc92be6ec04c745cb466118 retired_self_uses
hash vh1:d345d44eeb482c7d78c245966ff0753a78eeae59a93f8e30ccd38a93668f122a self_keyworded
hash vh1:35953a4c584ec8cac6dd8df9fc01510e0dd242831320d9b01e58186dd34b3471 contextual_keywords
hash vh1:8d8a320843025982159c5289f235a68b72371ddc4d9fab7da9fef789c3c7a9c2 above_bitor
hash vh1:6a0d4a9448c3426630b4838edda11f8c9a862a25bca3283594ca445d55224b0f binary_power
hash vh1:900ac5e2993301d5ea5ba50b7ca0282a1ce6663930555e2c8d92b936bbc22fee PREFIX_POWER
hash vh1:5caaf194590e855e688a647badf528468578bacd34a0b222da2bd61c0e93eeb3 word_as_name
hash vh1:cedf4c2557e0e04f15dd6e9221c6c51a32d1ed64e3a60f3a10071232c6f4bdef word_named
hash vh1:ce8a84c9c1653e562f2dcc107bbbf043234c403f7eaf3c00f7d28e101430c3bc parse
hash vh1:122f5c8d199320d8c7e2bc038bc400ba973c2ddc44b8d96e5083b83e258dea62 parse_seeded
hash vh1:440d5cb1c725d39ee69736741c37c2ee235f4f66158ed4d9b69fd85ab641da02 parse_legacy
hash vh1:ef2af75fa5a7c398089132b82d4e5cffa408abf2b9c7bab6ab57c76411180901 parse_source_legacy
hash vh1:e660c4593c76e27b061a361fdfcc95f9a3f019b7bdf72edb8dc0c792a2d7b9c6 parse_source_accepting_self
hash vh1:ec8bd207380c0410c591a13574e17ca743efb075e136f80f9030531580fd3b2a parse_source
