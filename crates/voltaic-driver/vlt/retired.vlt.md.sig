# voltaic interface 1.0 — generated, do not edit
edition 4.0
retired : &Program -> &str -> Vec<ParseError> ! mut at + diverge @ program shared, text shared
retired_site : &mut Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
refusal : &str -> &str -> Span -> ParseError @ message shared, help shared, span owned
tree_refusal : &str -> &Expr -> Option<ParseError> ! none @ text shared, e shared
brace_of : &str -> &Expr -> Option<usize> ! none @ text shared, e shared
constructed : &Expr -> bool @ head shared
spaced_unit : &str -> usize -> &[Expr] -> bool @ text shared, from shared, args shared
called : &Expr -> bool @ callee shared
lowercase : &str -> bool @ name shared
UNIT_MESSAGE : &str
UNIT_HELP : &str
token_refusals : &[Token] -> &mut Vec<ParseError> -> () ! mut at + diverge @ tokens shared, found shared
token_refusal : &Token -> Option<&Token> -> Option<&Token> -> Option<ParseError> ! none @ token owned, before owned, after shared
keyword_refusal : Keyword -> &Token -> Option<&Token> -> bool -> Option<ParseError> ! none @ word shared, token shared, before shared, glued shared
hash vh1:59f04e60bdca3674778376b350e239ff0cdb3fcb14f40333fb1a5f339cff8808 retired
hash vh1:bbc8fdb2de3d05c5e814dbb22fa99639c712dc6dfd3c834355d1ae2ba706bcce retired_site
