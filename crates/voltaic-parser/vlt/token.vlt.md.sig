# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:5d2aeee560266f85f41f258ed6a7a2bdd04c60c2f84a785e0fcefbf66bc9f76f expr_from_tokens
hash vh1:6e34e29457c6c84a5c70ad1cb7339ede2e4d9f622a3c03d0819ad2cf580dff7b flush_word
hash vh1:e9f71d0a77b1dc0c8b539a4c1afc92f6a7091ce697c064a11b96bb991be42b2b inline_rust
hash vh1:055e441a7fac168a2ceac9f3d70d35144860753129c832b977586b06ad348e0d is_word
hash vh1:4e0be9a5632b4ddce5e577064d7e5df047f014a6b185c9cc78ac435c9270d255 member_name
hash vh1:bf4c494bef8fd9322261b8b7554269935aae5b024226e394247ad0ddbc91d95f reserved_word
hash vh1:7e5ff83a77c19b39ef0e5a170bf302c241a719a1c8c564bc893b9941385e1abd rust_hatch
hash vh1:5ebc192ce015f873f36df4b254908b695958bf3ab4a2066c0aa714b4e4968e20 rust_string_body
hash vh1:27535db6fddab767da624cf215e2336f84c6039543c9b2368732989615b14e9f scan_run
hash vh1:9a2c748ff554bc53944dfad9e17868e23cfe6722ecd32de71878173f541886f0 substitute_var
hash vh1:1191736961a443db64871a7b93daf8b4c9b0e448c14d10568fa421c6c3f3899b token_text
hash vh1:0383fd502e11299f3f67dfd364d13555a99cae87eda850a0f9b48debf62e99cd unbrace
hash vh1:71fb87ac072e637a81253d2e26d126b96e5f97f73a03af398d8f56e41a53596b names_given
hash vh1:9664ddfb521c769d95f6ff6c1ae2ba94a0468c3deeae8446e89b8c5055d248b7 reserved_given
