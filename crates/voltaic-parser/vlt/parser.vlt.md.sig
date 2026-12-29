# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse : &[Token] -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut parser + mut running + mut it + mut settled + mut sig + panic + diverge @ toks shared, src_len shared
parse_seeded : &[Token] -> usize -> &[(String, voltaic_ast::Dimension)] -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut parser + mut running + mut it + mut settled + mut sig + panic + diverge @ toks shared, src_len shared, seeds shared
parse_legacy : &[Token] -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut parser + mut running + mut it + mut settled + mut sig + panic + diverge @ toks shared, src_len shared
run : Parser -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique, src_len owned
rest : Parser -> &[Token] @ it shared
program : Parser -> Vec<Item> ! mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique
items_until_dedent : Parser -> Result<Vec<Item>, ParseError> ! fail ParseError + mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique
item : Parser -> Result<Item, ParseError> ! fail ParseError + mut decl + mut equation + mut it + mut settled + mut sig + panic + diverge @ it unique
function : Parser -> &[String] -> Result<FnDecl, ParseError> ! fail ParseError + mut decl + mut equation + mut it + mut settled + mut sig + panic + diverge @ it unique, reserved shared
where_function : Parser -> Result<FnDecl, ParseError> ! fail ParseError + mut equation + mut it + mut settled + mut sig + panic + diverge @ it unique
owner_path : Parser -> Option<Ident> ! none + diverge @ it shared
skip_owner : Parser -> &str -> () ! mut it + diverge @ it unique, name shared
check_type_name : Parser -> bool ! diverge @ it shared
signed : Parser -> bool ! diverge @ it shared
peeked_name : Parser -> &str -> Result<Ident, ParseError> ! fail ParseError + diverge @ it shared, message shared
signature_head : Parser -> &Ident -> Result<SignatureHead, ParseError> ! fail ParseError + mut it + panic + diverge @ it unique, name shared
signature_abi : Parser -> Result<Option<String>, ParseError> ! fail ParseError + mut it + diverge @ it unique
equations : Parser -> Ident -> Vec<Trivia> -> usize -> &SignatureHead -> &[String] -> bool -> Result<FnDecl, ParseError> ! fail ParseError + mut equation + mut it + mut settled + mut sig + diverge @ it unique, name owned, leading owned, start owned, head shared, reserved shared, ends_on_a_new_name shared
unsigned_equations : Parser -> Ident -> Vec<Trivia> -> usize -> &[String] -> bool -> Result<FnDecl, ParseError> ! fail ParseError + mut equation + mut it + mut sig + diverge @ it unique, name owned, leading owned, start owned, reserved shared, ends_on_a_new_name shared
statements : Parser -> Result<Block, ParseError> ! fail ParseError + mut depth + mut running + mut it + mut stmts + panic + diverge @ it unique
indented_block : Parser -> Code -> &str -> Result<Block, ParseError> ! fail ParseError + mut depth + mut running + mut it + mut stmts + panic + diverge @ it unique, code shared, message shared
statement_block : Parser -> &str -> Result<Block, ParseError> ! fail ParseError + mut depth + mut running + mut it + mut stmts + panic + diverge @ it unique, message shared
at_statement_end : Parser -> bool ! diverge @ it shared
inline_body : Parser -> Result<Block, ParseError> ! fail ParseError + diverge @ it unique
opens_a_guard_list : Parser -> bool ! diverge @ it shared
guards : Parser -> Result<Vec<Guard>, ParseError> ! fail ParseError + mut it + panic + diverge @ it unique
tests_on_equals : Parser -> bool ! mut depth + mut equals + mut i + diverge @ it shared
is_wildcard : Parser -> bool ! diverge @ it shared
names_the_retired_catch_all : Parser -> bool ! diverge @ it shared
try_draw : Parser -> Result<Option<Expr>, ParseError> ! fail ParseError + mut it + panic + diverge @ it unique
try_binding : Parser -> Result<Option<Binding>, ParseError> ! fail ParseError + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut past_eq + mut running + mut it + mut stmts + panic + diverge @ it unique
else_tail : Parser -> Result<Option<Block>, ParseError> ! fail ParseError + mut depth + mut running + mut it + mut stmts + panic + diverge @ it unique
one_statement : Parser -> Expr -> usize -> Block @ it shared, expr owned, start owned
value_or_ladder : Parser -> Result<Expr, ParseError> ! fail ParseError + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut running + mut it + mut stmts + panic + diverge @ it unique
ladder : Parser -> Result<Expr, ParseError> ! fail ParseError + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut running + mut it + mut stmts + panic + diverge @ it unique
ladder_from : Parser -> Vec<Trivia> -> Result<Expr, ParseError> ! fail ParseError + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut running + mut it + mut stmts + panic + diverge @ it unique, first shared
scrutinee_tokens : Parser -> usize -> &Option<Condition> -> Option<Vec<TokenKind>> ! none + mut depth + mut i + diverge @ it shared, from shared, cond shared
looks_like_a_binding : Parser -> bool ! mut depth + mut i + mut past_eq + diverge @ it shared
reaches_an_else_tail : Parser -> bool ! mut depth + mut i + mut past_eq + diverge @ it shared
reaches_a_binding_eq : Parser -> bool ! mut depth + mut i + diverge @ it shared
type_expr : Parser -> &str -> Result<TypeExpr, ParseError> ! fail ParseError @ it unique, message shared
peek : Parser -> &Token ! diverge @ it shared
peek_at : Parser -> usize -> Option<&Token> ! none @ it shared, n shared
peek_span : Parser -> Span ! diverge @ it shared
starts_a_line : Parser -> bool @ it shared
declares_data : Parser -> &str -> bool @ it shared, name shared
mentions_within : Parser -> &str -> Span -> usize @ it shared, name shared, within shared
tokens : Parser -> &[Token] @ it shared
rebound_first : Parser -> &str -> Span -> bool @ it shared, name shared, within shared
peek_leading : Parser -> Vec<Trivia> ! diverge @ it shared
prev_span : Parser -> Span @ it shared
at_eof : Parser -> bool ! diverge @ it shared
check : Parser -> &TokenKind -> bool ! diverge @ it shared, kind shared
advance : Parser -> () ! mut it + diverge @ it unique
expect : Parser -> &TokenKind -> &str -> Result<(), ParseError> ! fail ParseError + mut it + diverge @ it unique, kind shared, message shared
expect_with : Parser -> Code -> &TokenKind -> &str -> Result<(), ParseError> ! fail ParseError + mut it + diverge @ it unique, code owned, kind shared, message owned
eat_keyword : Parser -> Keyword -> bool ! mut it + diverge @ it unique, kw shared
mentions : Parser -> &str -> (usize, usize) -> bool ! mut i + diverge @ it shared, name shared, range shared
position : Parser -> usize @ it shared
rewind : Parser -> usize -> () ! mut it @ it unique, mark shared
try_ident : Parser -> Option<Ident> ! none + mut it + diverge @ it unique
ident : Parser -> &str -> Result<Ident, ParseError> ! fail ParseError + mut it + diverge @ it unique, message owned
newline_with_trailing : Parser -> &str -> Result<Option<Trivia>, ParseError> ! fail ParseError + mut it + diverge @ it unique, message owned
just_dedented : Parser -> bool @ it shared
skip_separators : Parser -> () ! mut it + diverge @ it unique
skip_layout : Parser -> () ! mut it + diverge @ it unique
eof_trivia : Parser -> Vec<Trivia> @ it shared
recover_to_item : Parser -> () ! mut depth + mut running + mut it + diverge @ it unique
recover_to_stmt : Parser -> () ! mut depth + mut running + mut it + diverge @ it unique
new : &[Token] -> Parser @ toks owned
Parser.toks field
Parser.pos field
Parser.r#errors field
Parser.fixities field
Parser.owner field
Parser.bare_else field
Parser.legacy_data field
Parser.implicit_receiver field
Parser.member_owner field
Parser.member_params field
Parser.queued field
Parser.in_braces field
Parser.labels field
Parser.units field
Parser.run method
Parser.rest method
Parser.program method
Parser.items_until_dedent method
Parser.item method
Parser.function method
Parser.where_function method
Parser.owner_path method
Parser.skip_owner method
Parser.check_type_name method
Parser.signed method
Parser.peeked_name method
Parser.signature_head method
Parser.signature_abi method
Parser.equations method
Parser.unsigned_equations method
Parser.statements method
Parser.indented_block method
Parser.statement_block method
Parser.at_statement_end method
Parser.inline_body method
Parser.opens_a_guard_list method
Parser.guards method
Parser.is_wildcard method
Parser.names_the_retired_catch_all method
Parser.try_draw method
Parser.try_binding method
Parser.else_tail method
Parser.one_statement method
Parser.value_or_ladder method
Parser.ladder method
Parser.ladder_from method
Parser.scrutinee_tokens method
Parser.reaches_an_else_tail method
Parser.reaches_a_binding_eq method
Parser.type_expr method
Parser.peek method
Parser.peek_at method
Parser.peek_span method
Parser.starts_a_line method
Parser.declares_data method
Parser.mentions_within method
Parser.tokens method
Parser.rebound_first method
Parser.peek_leading method
Parser.prev_span method
Parser.at_eof method
Parser.check method
Parser.advance method
Parser.expect method
Parser.expect_with method
Parser.eat_keyword method
Parser.mentions method
Parser.position method
Parser.rewind method
Parser.try_ident method
Parser.ident method
Parser.newline_with_trailing method
Parser.just_dedented method
Parser.skip_separators method
Parser.skip_layout method
Parser.eof_trivia method
Parser.new method
hash vh1:9709d179e05597977210e5c5ecc5c9d0a0d29b49a10b64ce498517d95ab37ced parse
hash vh1:3111b5b69d9ccc807ced30bb1d9b1a50dac6614d93e926955276870e7b46495c parse_seeded
hash vh1:df68e0469fc3b13df64e0765dc461afb09347aab6dabf5e57afa6e48b2a3327e parse_legacy
hash vh1:b011bcf08243fc1bd2fe29095c2eea0a246e6649bcb3e9c340b3c7de45c1cd24 Parser
hash vh1:a03cd0f80307c1391e7d0718c20a0e4ef557bc846d49b7345f1889cd79e5b149 Parser::run
hash vh1:75c4f2ef7e072b0be067880e97f94304bebf6cdea676dc2e0e977d54d71c28fc Parser::rest
hash vh1:54c1dec3cb8d912162a1fb82e92f6ad1289e0e96b6a247d26a5bbbcddc67dccf Parser::items_until_dedent
hash vh1:d398352bdbf351d395ebd239140a5586c7a6f657c795caff80967747a0955d52 Parser::item
hash vh1:6efc58fddad6268fc49ac6b39ad7d2f309ae08dc479c9ff9711ffa6075a687d6 Parser::function
hash vh1:a7916adfc02e033bf47a38a408ff0a86db203e5d7e52d13d06cb55fee7b63986 Parser::where_function
hash vh1:973c8fa94ef27cf7ef547e2459c293dc513bd47faf0a7b8a8128071a92825d2f Parser::owner_path
hash vh1:ed7eae2440287b6cd326a68e6bf65499f7c0afa7c4def0580b68a6e6b50397cd Parser::skip_owner
hash vh1:c419e8bda6b9aa6a3fb7592f2d81f392532130c0ce87cd8cc0ae4595463a1235 Parser::check_type_name
hash vh1:baca3435d7b365206289ea4bf840523ed31b42172246d0f4504b0824c4df5eb5 Parser::signed
hash vh1:6e6a4e53c265571398a78b0fb29d8b580813b5db028b644eaa285f518d10c711 Parser::peeked_name
hash vh1:7924bf158dcc6e9f45351ca6c782ade2649358b13e46dc3df4cf4361e644d6bc Parser::signature_head
hash vh1:87994d2328e0301b3ffb72b048b698ec01e4cfd715b9e57cd0555c09fb33fd77 Parser::signature_abi
hash vh1:c36f08461080df3f2a3be600a935f39027c856a18fb437b13b89e6769ea184cf Parser::equations
hash vh1:b983dc11a2a747738a5f856c434027f8307cd03ac2ff0e9645fd8b1fd843ab33 Parser::unsigned_equations
hash vh1:6cda6c2dba34ff61678f8db0f988cd5783ec06a770fa8c608b5efee4c06ff623 Parser::statements
hash vh1:f255b0a146879e9c3af5c4fa8bf9af08fbecd327a4655f26292472cf4c1f6066 Parser::indented_block
hash vh1:b393cb149c3bf7266008e236d84a5f011c02c07cd0ec34915200c93d31fb78b5 Parser::statement_block
hash vh1:c8ebc4b4a224d5cb044d72b58960cfe48a312c9dfa3b398307df3cfc2b3eb0ac Parser::at_statement_end
hash vh1:e2be4a0e172d1b037034be64cd490b279edba746f72ef52fc389ef7d15c6df8f Parser::inline_body
hash vh1:10e15f77f878d3426046b5eedbb054db3412d520df08b46eebd009785b13f9bc Parser::opens_a_guard_list
hash vh1:5af7cd1e66c3262d6ffc3b649f1b35ab373fc4f142501298eb45c65759ee9266 Parser::guards
hash vh1:a2be4834a1b427909a0768fe2499af5b5c578db2c7b396c79db421f5f4b9da62 Parser::is_wildcard
hash vh1:4577c8d6810d28c5975f64e350aaac27ef2d9259d34bd058a52ae44bd7b6d59c Parser::names_the_retired_catch_all
hash vh1:bd624f9f53bad23c6904f018394de0a9803007854e3976b858a6a8ec1fc4f0a0 Parser::try_draw
hash vh1:40793a2c4c6364a6d5e7cb246ab77260f614e1bd61bf05ee22f1221eb109afea Parser::try_binding
hash vh1:8b0a7f77f03570c30532094d0448bd3d17af7c0fabb26e54a2eb175d9c602bc5 Parser::else_tail
hash vh1:8b632480b3d8c43e481eec22204c3783abeabbe204573488eed7dae5a9ef309d Parser::one_statement
hash vh1:6fcd8b67eafcc652c4efbbf988c4340c8a876702aafe98c1a6cb90b9e7948f97 Parser::value_or_ladder
hash vh1:e8dfaeb8a0370ff4ca368a70a357e5735222d98441646acfbd14881d9ae3f595 Parser::ladder
hash vh1:d4c92f9df0ff2cd7efb1f0973e58d9f3e7850a7bb6e235fb9ee416fe58ac405b Parser::reaches_an_else_tail
hash vh1:891727d883baa7fe0a5a3d54b804a12b63844f798c37673051034bba1db8ab8a Parser::reaches_a_binding_eq
hash vh1:21981bca48c42d4a09afd7f87df234f2467b93942b40734664cb3f202efc1777 Parser::type_expr
hash vh1:f1a0f2bc1cb9845beef57bfe7ec74b3be315685187e216246418ddc8f004814a Parser::peek
hash vh1:4f264401ac07632ea4a34f7c19b5d6869ad69a29428ae82bf940d6b168b14f77 Parser::peek_at
hash vh1:11bea0947079b57922fe8ce3bdb95ebaaf853f9416aa88bfd2865cc93f946bd4 Parser::peek_span
hash vh1:4e379ee2090238171c2079fc8dc6509bc112c6d0f76f4b53e1eda1b9eace9fb9 Parser::starts_a_line
hash vh1:53ef64bd6625dfa1303ba601fd50279f49e9d0e9aab2c8c49f7672a1750b99cf Parser::declares_data
hash vh1:62a947062ee268c113a120a3f028c805ce51874c0e3475e7b50850f467049c6b Parser::mentions_within
hash vh1:eb6b061f21b58341371a8b45652f65bff0e8d08cf194d4b71e7a1050919336b6 Parser::tokens
hash vh1:7d486426d31145d819496552a908119d6d4a773d8ab50d38207aeb9e7c7a8fe3 Parser::rebound_first
hash vh1:744dbeead82566ef05320e107e2e0cbfaf37466885b5fb5e9645004074693a89 Parser::peek_leading
hash vh1:a854978a0afa6162de3a3d6f9ab07d7533032a05930b39ded495ffefa467ad96 Parser::prev_span
hash vh1:7cc618032335f5c4251cea4311d136661cf518d5bc77ac65a638867a5e429825 Parser::at_eof
hash vh1:12001ceb755c1d3efe0a9504985e1f98b11ec4b179673585a3e230d90decd32f Parser::check
hash vh1:97f76ecad63c9474adb9c20dd55743518f56090e8ae9e2a0fd506d224e2f2ef9 Parser::advance
hash vh1:c2e0193b479dfca63e166cae15e6876088e5aa5f747c45746a549c9af484dffe Parser::expect
hash vh1:8927736e55295646885fcd90115cb4e608cf327fa9a442c680b04b602c3c7254 Parser::expect_with
hash vh1:0e081a66924ac3873c6bb7da9fcd071c5b9e1eae9dfb1969ddecb68de1db6bb4 Parser::eat_keyword
hash vh1:f27940a6ae18f0b534116f793b8deee76541f274c2598f5597dce04b9defe378 Parser::mentions
hash vh1:941fd13bacb691dc7c56f21b3c98f523477296c00a541d63c60ccce8a3ac9297 Parser::position
hash vh1:4e764e3c582f2288d49fd15153acc7300574ad5e99f4d18f30e47c8fcdaad46d Parser::rewind
hash vh1:41c4e541187491e4693e348a11f4e2fd28bfa1a282b4cc579f3af559f8dd14bc Parser::try_ident
hash vh1:254a02f3ec5db8409c3adbd02bc23696f3d8eafcff94bf1e039b1f7a14386149 Parser::ident
hash vh1:9c81cdad85056d704b0ff70cb5dce37ed9be9f38dc3762482d229b5ace329cab Parser::newline_with_trailing
hash vh1:249740c7eedcbf5dcdcb93db7add20299a543a7f3c923cbb35ee915a483a628a Parser::just_dedented
hash vh1:44b36111a436b852cff3c5c9caf5d4c6103615d9ce4e37d89a2c2c11b9e7e984 Parser::skip_separators
hash vh1:0852f081f58dce7f0eb58dc140eda1b2a47753a2799281aa413897f147b24026 Parser::skip_layout
hash vh1:e52bbda18e87af590b7462cc18e9a3689324a1cc9175c78e043bf1e65632e36f Parser::new
