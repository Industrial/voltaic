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
hash vh1:0807195e1f872eda3dca02ef98b07617173745465481493b334d9d05dccfcb08 expr_from_tokens
hash vh1:6e34e29457c6c84a5c70ad1cb7339ede2e4d9f622a3c03d0819ad2cf580dff7b flush_word
hash vh1:e9f71d0a77b1dc0c8b539a4c1afc92f6a7091ce697c064a11b96bb991be42b2b inline_rust
hash vh1:055e441a7fac168a2ceac9f3d70d35144860753129c832b977586b06ad348e0d is_word
hash vh1:3237f9e4704a7268d3fc96dc0f9dc861526365577639902e8c4f21f27851a714 member_name
hash vh1:cd6b7a5d083aee3fa3d0e1a322a1bd6f74a05a1c2bf04fb76f973f490b7f24eb reserved_word
hash vh1:7e5ff83a77c19b39ef0e5a170bf302c241a719a1c8c564bc893b9941385e1abd rust_hatch
hash vh1:5ebc192ce015f873f36df4b254908b695958bf3ab4a2066c0aa714b4e4968e20 rust_string_body
hash vh1:27535db6fddab767da624cf215e2336f84c6039543c9b2368732989615b14e9f scan_run
hash vh1:9a2c748ff554bc53944dfad9e17868e23cfe6722ecd32de71878173f541886f0 substitute_var
hash vh1:1191736961a443db64871a7b93daf8b4c9b0e448c14d10568fa421c6c3f3899b token_text
hash vh1:0383fd502e11299f3f67dfd364d13555a99cae87eda850a0f9b48debf62e99cd unbrace
hash vh1:71fb87ac072e637a81253d2e26d126b96e5f97f73a03af398d8f56e41a53596b names_given
hash vh1:0d264daadf1c786f4365341b841ef562e50f35ae6b88ecc74ea9c4f2aff9a86d reserved_given
