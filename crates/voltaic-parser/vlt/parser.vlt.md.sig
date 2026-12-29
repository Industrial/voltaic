# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse : &[Token] -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut running + mut it + mut settled + mut sig + panic + diverge @ toks owned, src_len unique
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
hash vh1:d58e696e88135be6d435c9d7dc72c6d6a3ada48624bc26ccb15fda393286195c parse
hash vh1:4ac390934c62dd01ea0b1c2e3a062103ed2567d029816ae371637fda584b6a88 parse_legacy
hash vh1:b011bcf08243fc1bd2fe29095c2eea0a246e6649bcb3e9c340b3c7de45c1cd24 Parser
hash vh1:7d1dd5857d367e17cd521770197b7b8346c82ae0073dd29086c280076402a056 Parser::run
hash vh1:75c4f2ef7e072b0be067880e97f94304bebf6cdea676dc2e0e977d54d71c28fc Parser::rest
hash vh1:930b80a8232838168ef79f31adb6f04d960349dc687c7c2e71342066ebd7d070 Parser::items_until_dedent
hash vh1:1c30ad03759645d35e7422da0d46f59e98cc2539bd8129ca681fa0fda2daf95c Parser::item
hash vh1:d5e863d9dd0f3c89534a83f01725ceb83ba96ab6db73a5178103064226536a47 Parser::function
hash vh1:f4b4322a2ea725fffe0f1fece7675ba8b0c51586d9729351396f573e526ef6e7 Parser::where_function
hash vh1:973c8fa94ef27cf7ef547e2459c293dc513bd47faf0a7b8a8128071a92825d2f Parser::owner_path
hash vh1:ed7eae2440287b6cd326a68e6bf65499f7c0afa7c4def0580b68a6e6b50397cd Parser::skip_owner
hash vh1:c419e8bda6b9aa6a3fb7592f2d81f392532130c0ce87cd8cc0ae4595463a1235 Parser::check_type_name
hash vh1:baca3435d7b365206289ea4bf840523ed31b42172246d0f4504b0824c4df5eb5 Parser::signed
hash vh1:6e6a4e53c265571398a78b0fb29d8b580813b5db028b644eaa285f518d10c711 Parser::peeked_name
hash vh1:a533f5bcf666637e007f46bcb646d215599b567a5d62da17dab3da9c185c74c7 Parser::signature_head
hash vh1:87994d2328e0301b3ffb72b048b698ec01e4cfd715b9e57cd0555c09fb33fd77 Parser::signature_abi
hash vh1:01effee39348aca811ea9a742c931d6b568c41c55227b5a46ea74f88780405e8 Parser::equations
hash vh1:7a74cc7a3d1712c6a0d81e40b3e838dac50b4e35857ed3bef8b6046c539a4d07 Parser::unsigned_equations
hash vh1:085a0d4737d327b010373b28e08ba9c1743ee85187012098e0c74242f996ada6 Parser::statements
hash vh1:322acea3a5216915799e2f62d6817bf1f962c6a76e6544dbf1ddaa4bc0871251 Parser::indented_block
hash vh1:f42b81c3bc4d9bc95667d34348e29145a244eb9a75e5c4a73c94c301a1238f72 Parser::statement_block
hash vh1:c8ebc4b4a224d5cb044d72b58960cfe48a312c9dfa3b398307df3cfc2b3eb0ac Parser::at_statement_end
hash vh1:8007d57b4d1ffae1a006e522cca754e729429c2f72b4177f2c77ffa37be0f63a Parser::inline_body
hash vh1:10e15f77f878d3426046b5eedbb054db3412d520df08b46eebd009785b13f9bc Parser::opens_a_guard_list
hash vh1:307003916d3f5b0a27118ac86b20638a46f37c88359e5799f6a4535d37d80f97 Parser::guards
hash vh1:a2be4834a1b427909a0768fe2499af5b5c578db2c7b396c79db421f5f4b9da62 Parser::is_wildcard
hash vh1:4577c8d6810d28c5975f64e350aaac27ef2d9259d34bd058a52ae44bd7b6d59c Parser::names_the_retired_catch_all
hash vh1:732c51451853ffc13fc3d8551b89a3995148f4204fd8e5d2dbe3187aae124f64 Parser::try_draw
hash vh1:5b51898cbe1b6651bfd29aec6113fd09b546447f353cc6f32e6d4af8804056ea Parser::try_binding
hash vh1:2e1bc925cf754353a537dd4dc635fc126d2c4f4446c68cb714a076b5695672d9 Parser::else_tail
hash vh1:8b632480b3d8c43e481eec22204c3783abeabbe204573488eed7dae5a9ef309d Parser::one_statement
hash vh1:b2d3d3ebd7d0c2bbbe014424a9ec61c91716536970bf545cfcd66d6eff5a84f8 Parser::value_or_ladder
hash vh1:367def1e96afdec17be60f159cba35981353842751b77aa74d956834dc1f78e9 Parser::ladder
hash vh1:d4c92f9df0ff2cd7efb1f0973e58d9f3e7850a7bb6e235fb9ee416fe58ac405b Parser::reaches_an_else_tail
hash vh1:891727d883baa7fe0a5a3d54b804a12b63844f798c37673051034bba1db8ab8a Parser::reaches_a_binding_eq
hash vh1:2a1b5268f1eda328f2cc10276c45570fc292dc5fbfcefdd1440cc76db9ecec6d Parser::type_expr
hash vh1:f1a0f2bc1cb9845beef57bfe7ec74b3be315685187e216246418ddc8f004814a Parser::peek
hash vh1:4f264401ac07632ea4a34f7c19b5d6869ad69a29428ae82bf940d6b168b14f77 Parser::peek_at
hash vh1:11bea0947079b57922fe8ce3bdb95ebaaf853f9416aa88bfd2865cc93f946bd4 Parser::peek_span
hash vh1:4e379ee2090238171c2079fc8dc6509bc112c6d0f76f4b53e1eda1b9eace9fb9 Parser::starts_a_line
hash vh1:53ef64bd6625dfa1303ba601fd50279f49e9d0e9aab2c8c49f7672a1750b99cf Parser::declares_data
hash vh1:62a947062ee268c113a120a3f028c805ce51874c0e3475e7b50850f467049c6b Parser::mentions_within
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
