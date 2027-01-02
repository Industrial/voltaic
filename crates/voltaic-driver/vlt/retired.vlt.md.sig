# voltaic interface 1.0 — generated, do not edit
edition 4.0
retired : &Program -> &str -> Vec<ParseError> ! mut at + diverge @ program shared, text shared
retired_site : &mut Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
refusal : &str -> &str -> Span -> ParseError @ message shared, help shared, span owned
written_constants : &[Item] -> &str -> &mut Vec<ParseError> -> () ! diverge @ items shared, text shared, found shared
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
hash vh1:eed89a552ce1b12e03d10ba886fe2d46dc21c5ef12255114c54717275c559c3f retired
hash vh1:b88eba097a5b46fcadcd36aa309c71b632fc0847717c664f071b105a4b1151b4 retired_site
