# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
statements : Parser -> Result<Block, ParseError> ! fail ParseError + mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique
indented_block : Parser -> Code -> &str -> Result<Block, ParseError> ! fail ParseError + mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique, code shared, message shared
statement_block : Parser -> &str -> Result<Block, ParseError> ! fail ParseError + mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique, message shared
at_statement_end : Parser -> bool ! diverge @ it shared
inline_body : Parser -> Result<Block, ParseError> ! fail ParseError + diverge @ it unique
opens_a_guard_list : Parser -> bool ! diverge @ it shared
guards : Parser -> Result<Vec<Guard>, ParseError> ! fail ParseError + mut it + panic + diverge @ it unique
tests_on_equals : Parser -> bool ! mut depth + mut equals + mut i + diverge @ it shared
is_wildcard : Parser -> bool ! diverge @ it shared
names_the_retired_catch_all : Parser -> bool ! diverge @ it shared
try_draw : Parser -> Result<Option<Expr>, ParseError> ! fail ParseError + mut it + panic + diverge @ it unique
try_binding : Parser -> Result<Option<Binding>, ParseError> ! fail ParseError + mut body + mut chained + mut decl + mut depth + mut equals + mut equation + mut fallback + mut i + mut past_eq + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique
else_tail : Parser -> Result<Option<Block>, ParseError> ! fail ParseError + mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique
one_statement : Parser -> Expr -> usize -> Block @ it shared, expr owned, start owned
value_or_ladder : Parser -> Result<Expr, ParseError> ! fail ParseError + mut body + mut chained + mut decl + mut depth + mut equals + mut equation + mut fallback + mut i + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique
ladder : Parser -> Result<Expr, ParseError> ! fail ParseError + mut body + mut chained + mut decl + mut depth + mut equals + mut equation + mut fallback + mut i + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique
ladder_from : Parser -> Vec<Trivia> -> Result<Expr, ParseError> ! fail ParseError + mut body + mut chained + mut decl + mut depth + mut equals + mut equation + mut fallback + mut i + mut running + mut it + mut settled + mut sig + panic + diverge @ it unique, first shared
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
hash vh1:b011bcf08243fc1bd2fe29095c2eea0a246e6649bcb3e9c340b3c7de45c1cd24 Parser
hash vh1:199962686c5ffab362bbcf817d7ba915776add873d705cc92d0e76b5f2ae32c5 Parser::run
hash vh1:75c4f2ef7e072b0be067880e97f94304bebf6cdea676dc2e0e977d54d71c28fc Parser::rest
hash vh1:62cb3371b26868bdaae8c534b84b45ad254d1cd765a2c5222c5403ca0ceafba4 Parser::items_until_dedent
hash vh1:86c3be5650fdaf44c0ac1a014493bd9e219dcc0ea093a1b7b82849cc1a5a2df0 Parser::item
hash vh1:e61d157083b73a8c17f4d8ee203f85a8efa7bf080ca427a48a1999e9fd8b8355 Parser::function
hash vh1:defa36841a912250d5c0e3c26a44fc63dde4c5275783906e61047e7332fc78b6 Parser::where_function
hash vh1:b4ffaabc57a96f882c2617f9d749fbbccbb108d227413696ae074d6f61ed98b2 Parser::owner_path
hash vh1:6e343bfc77fd45f25a78b959f4058ec9b35258ba7a6002dbf74cd41fef032be7 Parser::skip_owner
hash vh1:340db36b72ef2fda265484e4449187594c10a8e53bf2e69ead5c5871bdbef044 Parser::check_type_name
hash vh1:54e481a0b7dae68d52f764abe8a05faf91b2ffaeb012763480e8433190839056 Parser::signed
hash vh1:5f20ea76a84eb976ce2be58b35c570862401360dfef7983b019cc915b4e5d1f6 Parser::peeked_name
hash vh1:45d7a673533a46ff7f18255e95844c7544baf7f07b92917550169e473f0272cb Parser::signature_head
hash vh1:0a910cbf6b09a003ba900d90d049912ed1f7a8aa2bec1509ba70e4f5c0ff32a3 Parser::signature_abi
hash vh1:c0dddfd385b4c827c85df757de33a706f35e3252eca4e9340732a9cc76fde55d Parser::equations
hash vh1:6611f2e47d8093ebe29dcc16788723d427b4a80527a6a5f8de44bc0f1229c36e Parser::unsigned_equations
hash vh1:c6fcf33c7a5ba80a20a6b14c7aeb38d0aa61f72aad180788b877d9c90f50612f Parser::statements
hash vh1:e934b8da600dc790ebab369cd4e5d9cbd92b03c4b4193257cce2127edffa6e36 Parser::indented_block
hash vh1:a548f2a64e55083e49b67179a2cbfc3da8c2818aa454533cc43dba6a73a0816f Parser::statement_block
hash vh1:3f5acddc0627d1faab934a474a344e8970966983f4b6a2afc86acd2cbde4d0d0 Parser::at_statement_end
hash vh1:c967b55e94cf327ffd1b43c1eec1236c68a6afc2ac3fa83f8d97d7bc95073bfc Parser::inline_body
hash vh1:96805305af463740aad1cf2c31063049dc9ee9512bcc7952bbcb6109def3644f Parser::opens_a_guard_list
hash vh1:38b10836b48ac59f1e802b9586270f396681f1e4f8d204a78625fd8b6da1a8a4 Parser::guards
hash vh1:364f03de84db14bf3db282109ab1b878a8cefbca6a68d4b971ec40d5216a2120 Parser::is_wildcard
hash vh1:83d4ef4ae64a92162ca34d891dc62c3a273189dc74f865592f82646972836524 Parser::names_the_retired_catch_all
hash vh1:b0d6444ff18ce5512f114ed1a399d33b3109b72516cd374258b4b0fecd512029 Parser::try_draw
hash vh1:6977f4fd6f51477e33ee8183c2e2cf6b1d93f23d7aec0cdd47202ecfc9051ec4 Parser::try_binding
hash vh1:9dbb812b6f21ad26911e307476ea1fc72cfd7a21f1bc396884747991def97e5a Parser::else_tail
hash vh1:a43ceee504952761922a3c1f18b627128a08ae89ef51fe5f72ca6f8adf995fa2 Parser::one_statement
hash vh1:e1ee2a0f81c4d07d4d8ffa498f57f1bd4f3cad9d9fb39e09068f63bb348aaac5 Parser::value_or_ladder
hash vh1:f06095845ed8e9e416b93d4588b4d7cd395986414e799642fee71676b78f58fa Parser::ladder
hash vh1:a68bb652b6ceca3320b8aed90484307c1f0f83011da68a63bb036bf51a4c2757 Parser::reaches_an_else_tail
hash vh1:06d59c2dbf9c967edf42ef5544ca4c3017cc07330b71e7ea8115d85e0ea3bef7 Parser::reaches_a_binding_eq
hash vh1:c892e5848ca65c59bcf1d6a0b9d44a12e55286e165bb9afc3b30aede6d0daa8d Parser::type_expr
hash vh1:e11a4d762d45a8d724b83628b4a6ea6a8e4fc7e86d4f4da7e8dda538ad95b4df Parser::peek
hash vh1:4f264401ac07632ea4a34f7c19b5d6869ad69a29428ae82bf940d6b168b14f77 Parser::peek_at
hash vh1:a36083ef3d91690d7051403cd50e2fb69b527ecc9d353a592b3581ed4fc786bd Parser::peek_span
hash vh1:4e379ee2090238171c2079fc8dc6509bc112c6d0f76f4b53e1eda1b9eace9fb9 Parser::starts_a_line
hash vh1:53ef64bd6625dfa1303ba601fd50279f49e9d0e9aab2c8c49f7672a1750b99cf Parser::declares_data
hash vh1:62a947062ee268c113a120a3f028c805ce51874c0e3475e7b50850f467049c6b Parser::mentions_within
hash vh1:eb6b061f21b58341371a8b45652f65bff0e8d08cf194d4b71e7a1050919336b6 Parser::tokens
hash vh1:4378f9d7fee22adb1ef4569744d0f8a86781af91678fed8f24e73ae9f69ae96c Parser::rebound_first
hash vh1:59b064857a6dfa31f0c52aa9f3dccedaeb599357dc92cea5b23a4295aed2c0f4 Parser::peek_leading
hash vh1:f60a917820bd02d96764cc7abd236b96e42e136adfdfe0eb857831987102d301 Parser::prev_span
hash vh1:eb7acda2f4c2d2afa631a0903640c12ae25cbba0af8f68030353f10855e851a0 Parser::at_eof
hash vh1:d9e176e24384bff73c307291938b65e695d1b21ebb34800cea0909ae67a8e44a Parser::check
hash vh1:87f10e4cb76a69de0046eb0b1ceae93525bff9d318e3a9f18b9c7e1d97835c73 Parser::advance
hash vh1:ed85d7589def111b9b1a9e1273e9cb0ac51e0236a20ef306df05325bf9e9c34c Parser::expect
hash vh1:564c62ef6fb5e3e957cea90a9cfae494434ee9e2f8bf7fc0de64b1b36d426354 Parser::expect_with
hash vh1:410b66d290e27f79720b4c43325d410eae942adb3a915ed0cdd190733d628d78 Parser::eat_keyword
hash vh1:9f6dfd26bc24e57a2d25df0316cc5dbbbd757832ca63ad2274d4ad9e57ea040b Parser::mentions
hash vh1:941fd13bacb691dc7c56f21b3c98f523477296c00a541d63c60ccce8a3ac9297 Parser::position
hash vh1:4e764e3c582f2288d49fd15153acc7300574ad5e99f4d18f30e47c8fcdaad46d Parser::rewind
hash vh1:6b939e1d9e1c5c5a9d682ee4b6376ac921956afb593dce7d6557d2238166092c Parser::try_ident
hash vh1:7a43a4bee8acc2db4712e01ca938283b64599dc2ddc76ef353131d77f044b91f Parser::ident
hash vh1:565d3fa17bb9a5cf441c67a5db8d45ff8b143757fd249cfc443e03cae21605b6 Parser::newline_with_trailing
hash vh1:249740c7eedcbf5dcdcb93db7add20299a543a7f3c923cbb35ee915a483a628a Parser::just_dedented
hash vh1:1c02c085a2cd537da430d4777848940ed7807490cda00c6f8f1a4599629225f6 Parser::skip_separators
hash vh1:1eeddf5b74af65c52dcb64ddf8cf53407f34c0a3bb13e154508ffa1d3a8e8e40 Parser::skip_layout
hash vh1:e52bbda18e87af590b7462cc18e9a3689324a1cc9175c78e043bf1e65632e36f Parser::new
