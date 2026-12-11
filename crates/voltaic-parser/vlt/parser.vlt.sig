# voltaic 2 signature sidecar — generated, do not edit
parse : &[Token] -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut running + mut self + mut settled + mut sig + panic @ toks owned, src_len unique
parse_legacy : &[Token] -> usize -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut parser + mut running + mut self + mut settled + mut sig + panic @ toks shared, src_len shared
run : usize -> Parser -> Result<Program, Vec<ParseError>> ! fail Vec<ParseError> + mut decl + mut depth + mut equation + mut running + mut self + mut settled + mut sig + panic @ src_len owned, self unique
program : Parser -> Vec<Item> ! mut decl + mut depth + mut equation + mut running + mut self + mut settled + mut sig + panic @ self unique
items_until_dedent : Parser -> Result<Vec<Item>, ParseError> ! fail ParseError + mut decl + mut depth + mut equation + mut running + mut self + mut settled + mut sig + panic @ self unique
item : Parser -> Result<Item, ParseError> ! fail ParseError + mut decl + mut equation + mut self + mut settled + mut sig + panic @ self unique
function : &[String] -> Parser -> Result<FnDecl, ParseError> ! fail ParseError + none + mut decl + mut equation + mut self + mut settled + mut sig + panic @ reserved shared, self unique
where_function : Parser -> Result<FnDecl, ParseError> ! fail ParseError + none + mut equation + mut self + mut settled + mut sig + panic @ self unique
owner_path : Parser -> Option<Ident> ! none @ self shared
skip_owner : &str -> Parser -> () ! none + mut self @ name shared, self unique
check_type_name : Parser -> bool @ self shared
signed : Parser -> bool ! none @ self shared
peeked_name : &str -> Parser -> Result<Ident, ParseError> ! fail ParseError @ message shared, self shared
signature_head : &Ident -> Parser -> Result<SignatureHead, ParseError> ! fail ParseError + mut self + panic @ name shared, self unique
signature_abi : Parser -> Result<Option<String>, ParseError> ! fail ParseError + mut self @ self unique
equations : Ident -> Vec<Trivia> -> usize -> &SignatureHead -> &[String] -> bool -> Parser -> Result<FnDecl, ParseError> ! fail ParseError + none + mut equation + mut self + mut settled + mut sig @ name owned, leading owned, start owned, head shared, reserved shared, ends_on_a_new_name shared, self unique
unsigned_equations : Ident -> Vec<Trivia> -> usize -> &[String] -> bool -> Parser -> Result<FnDecl, ParseError> ! fail ParseError + none + mut equation + mut self + mut sig @ name owned, leading owned, start owned, reserved shared, ends_on_a_new_name shared, self unique
statements : Parser -> Result<Block, ParseError> ! fail ParseError + mut depth + mut running + mut self + mut stmts + panic @ self unique
indented_block : Code -> &str -> Parser -> Result<Block, ParseError> ! fail ParseError + mut depth + mut running + mut self + mut stmts + panic @ code shared, message shared, self unique
statement_block : &str -> Parser -> Result<Block, ParseError> ! fail ParseError + mut depth + mut running + mut self + mut stmts + panic @ message shared, self unique
at_statement_end : Parser -> bool @ self shared
inline_body : Parser -> Result<Block, ParseError> ! fail ParseError @ self shared
opens_a_guard_list : Parser -> bool ! none @ self shared
guards : Parser -> Result<Vec<Guard>, ParseError> ! fail ParseError + none + mut self + panic @ self unique
tests_on_equals : Parser -> bool ! mut depth + mut equals + mut i @ self shared
is_wildcard : Parser -> bool @ self shared
names_the_retired_catch_all : Parser -> bool ! none @ self shared
try_draw : Parser -> Result<Option<Expr>, ParseError> ! fail ParseError + mut self + panic @ self unique
try_binding : Parser -> Result<Option<Binding>, ParseError> ! fail ParseError + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut past_eq + mut running + mut scrutinee + mut self + mut stmts + panic @ self owned
else_tail : Parser -> Result<Option<Block>, ParseError> ! fail ParseError + mut depth + mut running + mut self + mut stmts + panic @ self unique
one_statement : Expr -> usize -> Parser -> Block @ expr owned, start owned, self shared
value_or_ladder : Parser -> Result<Expr, ParseError> ! fail ParseError + none + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut running + mut scrutinee + mut self + mut stmts + panic @ self owned
ladder : Parser -> Result<Expr, ParseError> ! fail ParseError + none + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut running + mut scrutinee + mut self + mut stmts + panic @ self unique
ladder_from : Vec<Trivia> -> Parser -> Result<Expr, ParseError> ! fail ParseError + none + mut body + mut chained + mut depth + mut equals + mut fallback + mut i + mut running + mut scrutinee + mut self + mut stmts + panic @ first shared, self unique
scrutinee_tokens : usize -> &Option<Condition> -> Parser -> Option<Vec<TokenKind>> ! none + mut depth + mut i @ from shared, cond shared, self shared
looks_like_a_binding : Parser -> bool ! mut depth + mut i + mut past_eq @ self shared
reaches_an_else_tail : Parser -> bool ! mut depth + mut i + mut past_eq @ self shared
reaches_a_binding_eq : Parser -> bool ! mut depth + mut i @ self shared
type_expr : &str -> Parser -> Result<TypeExpr, ParseError> ! fail ParseError @ message shared, self shared
peek : Parser -> &Token @ self shared
peek_at : usize -> Parser -> Option<&Token> ! none @ n shared, self shared
peek_span : Parser -> Span @ self shared
mentions_within : &str -> Span -> Parser -> usize @ name shared, within shared, self shared
rebound_first : &str -> Span -> Parser -> bool @ name shared, within shared, self shared
peek_leading : Parser -> Vec<Trivia> @ self shared
prev_span : Parser -> Span @ self shared
at_eof : Parser -> bool @ self shared
check : &TokenKind -> Parser -> bool @ kind shared, self shared
advance : Parser -> () ! mut self @ self unique
expect : &TokenKind -> &str -> Parser -> Result<(), ParseError> ! fail ParseError + mut self @ kind shared, message shared, self unique
expect_with : Code -> &TokenKind -> &str -> Parser -> Result<(), ParseError> ! fail ParseError + mut self @ code owned, kind shared, message owned, self unique
eat_keyword : Keyword -> Parser -> bool ! mut self @ kw shared, self unique
mentions : &str -> (usize, usize) -> Parser -> bool ! mut i @ name shared, range shared, self shared
position : Parser -> usize @ self shared
rewind : usize -> Parser -> () ! mut self @ mark shared, self unique
try_ident : Parser -> Option<Ident> ! none + mut self @ self unique
ident : &str -> Parser -> Result<Ident, ParseError> ! fail ParseError + mut self @ message owned, self unique
newline_with_trailing : &str -> Parser -> Result<Option<Trivia>, ParseError> ! fail ParseError + mut self @ message owned, self unique
just_dedented : Parser -> bool @ self shared
skip_separators : Parser -> () ! mut self @ self unique
skip_layout : Parser -> () ! mut self @ self unique
eof_trivia : Parser -> Vec<Trivia> @ self shared
recover_to_item : Parser -> () ! mut depth + mut running + mut self @ self unique
recover_to_stmt : Parser -> () ! mut depth + mut running + mut self @ self unique
new : &[Token] -> Parser @ toks owned
one_scrutinee : &[Option<Vec<TokenKind>>] -> &[(Option<Condition>, Block, usize, Vec<Trivia>)] -> bool @ heads shared, rows shared
same_kinds : &[TokenKind] -> &[TokenKind] -> bool @ a shared, b shared
same_kind : &TokenKind -> &TokenKind -> bool @ a shared, b shared
match_rows : Vec<(Option<Condition>, Block, usize, Vec<Trivia>)> -> usize -> Expr ! mut scrutinee + panic @ rows shared, end owned
Parser.toks field
Parser.pos field
Parser.r#errors field
Parser.fixities field
Parser.owner field
Parser.bare_else field
Parser.legacy_data field
Parser.implicit_receiver field
Parser.member_owner field
Parser.queued field
Parser.run method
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
