# voltaic interface 1.0 — generated, do not edit
edition 4.0
application : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p owned
has_no_fields : &Expr -> bool ! diverge @ __vlt_a0 shared
field_of_a_closure : &Expr -> Option<Span> ! none + diverge @ e shared
atom : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p shared
argument : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p shared
binary_op : &mut Parser -> Option<BinaryOp> ! none @ p shared
digit_precedence : &str -> Option<u8> ! none @ __vlt_a0 shared
operator_chains : &Parser -> &Ident -> bool @ p shared, spelling shared
previous_comparison : &Expr -> BinaryOp -> Option<(BinaryOp, Expr)> ! none @ lhs shared, next shared
unchainable : BinaryOp -> BinaryOp -> Span -> ParseError @ before shared, next shared, at owned
at_pipe : &Parser -> bool @ p shared
retired_pipe : &Parser -> ParseError @ p shared
opens_an_indented_body : &Parser -> bool @ p shared
retired_try : &Parser -> ParseError @ p shared
retired_composition : &Parser -> Option<ParseError> ! none @ p shared
retired_coalesce : &Parser -> Option<ParseError> ! none @ p shared
refused_turbofish : &Parser -> Option<ParseError> ! none @ p shared
retired_catch : &Parser -> Option<ParseError> ! none @ p shared
unbracketed_typed_parameter : &Expr -> &str -> &TokenKind -> bool @ lhs shared, ty shared, next shared
ends_a_pattern_run : &Parser -> bool @ p shared
names_a_binder : &str -> bool @ name shared
parse_expr : &mut Parser -> u8 -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p shared, min shared
parse_spine : &mut Parser -> Result<Vec<TypeExpr>, ParseError> ! fail ParseError + diverge @ p shared
postfix : &mut Parser -> Expr -> Result<Result<Expr, Expr>, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p unique, lhs owned
takes_a_bang : &Expr -> bool @ __vlt_a0 shared
bang_call : Expr -> Span -> Span -> Expr @ lhs shared, span owned, bang owned
is_bang_call : &Expr -> bool @ e shared
glued_mode : &Parser -> Option<Ident> ! none @ p shared
prefix : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p owned
opens_a_bare_lambda : &Parser -> bool @ p shared
starts_an_argument : &Parser -> bool @ p shared
word_ahead : &Parser -> &str -> bool @ p shared, word shared
starts_an_operand : &TokenKind -> bool @ kind shared
word_power : &Parser -> Option<(BinaryOp, u8, u8)> ! none @ p shared
starts_argument : &TokenKind -> bool @ __vlt_a0 shared
unary_op : &mut Parser -> Option<UnaryOp> ! none @ p shared
user_rung : &Parser -> Option<(Ident, Fixity, u8, u8, String, u8)> ! none @ p shared
group : &mut Parser -> usize -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p shared, start owned
opens_a_borrow : &Parser -> bool @ p shared
opens_a_hole : &Parser -> bool @ p shared
hole : &mut Parser -> Result<Expr, ParseError> ! fail ParseError @ p shared
glued_name : &Token -> bool @ t shared
opens_a_list_argument : &Parser -> &Expr -> bool ! mut at + mut depth + diverge @ p shared, head shared
brackets_a_list : &Parser -> bool ! mut at + mut depth + diverge @ p shared
ABOVE_AND_AND : u8
IS_POWER : u8
CAST_POWER : u8
MODE_NAMES : &[&str]
hash vh1:6678e985f56e260bccec13717691b1b5a15439df5e2a45bc10f62c812906e12f ABOVE_AND_AND
hash vh1:463a4835554911a7edcf3d0d93859dfcdc884afce8ecdf44dafab4b38119d573 IS_POWER
hash vh1:8b020ba41c7c80736f540baf1df6a7a52ab7149cf105a39b3c04d1de59ce33f8 CAST_POWER
hash vh1:cf9817b2831b477f1855de8c60bf6ece7018120e2c7db9bdaa66377c01b161cd application
hash vh1:4213faaad5a06a4e6bde6a1e1bbca9cce32731a08fa176c91448c62d6c48742d has_no_fields
hash vh1:f1cda662a18300a1f2dfe6db8ad1a14424a10cf5337649aa2d5cefc5373d0239 field_of_a_closure
hash vh1:f00bac77e06ec35f5d318a34d740d171d4ed35869247e243464d83463948eea9 atom
hash vh1:b6d7ed6b6bce068c2fe1dd0a344678dbee5cc2afd184b334a15e3926398edb5a binary_op
hash vh1:94379740760d36d69edb77007ceec67439899cc4c713479f0cacc68ae12ef315 digit_precedence
hash vh1:48e828f801ec20f9c62427d332de1943bd0ba4a5a321d22b4d9c8debc1fc9bab operator_chains
hash vh1:36733f260ee8f3a72b636eabf89e395e0f1ee811105d9b9301068e92abab0e16 at_pipe
hash vh1:6453764002317bd152dfb851272ce31015ba7fb3af9e3d4433e28ff680a23a60 retired_pipe
hash vh1:0118eb3f1622dd3ae5b3e62283f57dc7f5ef43530e920f029c5049f761c483b1 retired_try
hash vh1:41359eee72557c887802b9a861d063017be83cfb5bb4aa15b5bfe3ba4efc097d retired_composition
hash vh1:0d4d3843634b95e6b0923e66d36f3ba0a79f3e920500ad91cc170eb94b441ce0 retired_coalesce
hash vh1:c5bb81394343df98c62a57ebab4d8346627949c59eabb0315d4e1078f89cb985 refused_turbofish
hash vh1:8382eb8401302c7eb2200d6044ad0298f49cecf44dea0cbe6d3573fd19e88f18 retired_catch
hash vh1:d95cc888e46991a71bfb18db144f7de6394eb170b0646392ed0f70a5354fc621 parse_expr
hash vh1:fd591ed51ca4e9b5edef82e037c1d6e35ae81aeea3fee60c2eda3369670a3eea parse_spine
hash vh1:6791f20c4150d2105113800f7337640841690891466a709bc580d09a8058ef44 postfix
hash vh1:ee9607de0f0d638bdb11d336a42f99819f6ef4bbb85e1eca8068ebce7e0ba8dd MODE_NAMES
hash vh1:c2e4c8c78a7723c260cc28c9435babb932d465ecd5527e5d3a59cf3a6f89bbc3 prefix
hash vh1:77b0ce34f39e9cef4a6c42a1333e33ca06b3e3d09518d73ed081c33e52c62806 opens_a_bare_lambda
hash vh1:a47273fa70700b656f7a4da283170cb7fdd8a67c021a184b99e7a3e39229d3ad starts_an_argument
hash vh1:bd216d1afa79627d8a051de84d492e4a68bdef3168c03de3b343b3cc047aff69 word_ahead
hash vh1:d4a30f25d312966ebf8ae10bd0231f16fc486c15d00106de3f053f0e3cef2a95 starts_an_operand
hash vh1:a25d0aa7f625f718b9fda5047aa67844e36f676160bed2297748b9c292639154 word_power
hash vh1:5a236e07c455772eaa435d4a8b98d907128424e65198f246a5eb8eee29923ff9 starts_argument
hash vh1:793572fa223f64da9026ac077c646a585920b78131379b960fa2c0693ad7e255 unary_op
hash vh1:4bd5ad25be96348dad209a2df0281a24abf5eb6f7f6db4b703f6c32650b00af5 user_rung
hash vh1:ce451799aa47483cd3834c4707dc4d35b1a9c1b41c52c8f582cdb604cdb9ca09 opens_a_borrow
hash vh1:7e09b23150768f108bb4faf7da3a0b73793293e59e068af3c54099e6d77c2ad7 opens_a_hole
hash vh1:d78dc1e95fa2941ab84295b9fa6218ed93482d8ebc91c5b32072e6b1d3cf2fe5 hole
hash vh1:454cbd4abeb62f6f1dc5213980600c9fef7b64ee1366b63b18ad56a773923603 opens_a_list_argument
