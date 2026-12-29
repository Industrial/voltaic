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
hash vh1:512d7c835a86732fac07e376092883e5f174ead63bfada7301e2da3f735c071a expr_from_tokens
hash vh1:8f1add1504e5185c76f3d01e66823d6c43c88a04dc276a5b44ba61770c123750 flush_word
hash vh1:8d3ab06a23017fd1c655b4cd04f98d157cc1c5dfaeea4145e14a845ddc4ff10d inline_rust
hash vh1:055e441a7fac168a2ceac9f3d70d35144860753129c832b977586b06ad348e0d is_word
hash vh1:4d28cfbbda5d3e23f95969540a93be454033f30053fa0324740066221d77d9a3 member_name
hash vh1:466af41fafb66c596cc4acfc234aa4de347d4721e87c635bcae10e38bbe09700 reserved_word
hash vh1:fb67660769b39337034ecc170ce6da04ebc8c1ccc3b6b1238d63b19a0af2dad9 rust_hatch
hash vh1:5ebc192ce015f873f36df4b254908b695958bf3ab4a2066c0aa714b4e4968e20 rust_string_body
hash vh1:f451b6002ebb4e3f75ebd405909c3d8cfb8f67c192c948269eccf1df823d152b scan_run
hash vh1:e565dcd0283ed8633ecf7704de7065f455e6aed5d0ff6362bd1e30ac825b0d52 substitute_var
hash vh1:1191736961a443db64871a7b93daf8b4c9b0e448c14d10568fa421c6c3f3899b token_text
hash vh1:0383fd502e11299f3f67dfd364d13555a99cae87eda850a0f9b48debf62e99cd unbrace
hash vh1:2cf2b7921cadee7061a45c79055d0244e5eb9e0cd4b16ed4e36a9093023739bc names_given
hash vh1:daaa4923f3c143b6a053c2dc48f52f83988e28450a57df9f382c54ab4c718af9 reserved_given
