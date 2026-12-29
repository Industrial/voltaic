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
parse_expr : &mut Parser -> u8 -> Result<Expr, ParseError> ! fail ParseError + mut arg + mut at + mut depth + mut expr + mut head + mut interpolates + mut lhs + mut p + panic + diverge @ p owned, min shared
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
hash vh1:7b6129e00f8b857cea41b84eb6b0b1e17bc0bf1eea8ed800b454635abad974c5 application
hash vh1:4213faaad5a06a4e6bde6a1e1bbca9cce32731a08fa176c91448c62d6c48742d has_no_fields
hash vh1:b1632c3a8a04dec804a46972cc57c6eedeb69df6e59bc47e30f36abb4c27f8b5 field_of_a_closure
hash vh1:d2808b77b2a163503a1e50a8fa4cf2dfa8bbc38ca337d471b2eb8539443d42f0 atom
hash vh1:fd37fbd91175b2d43a2bdd79654ccdc650088498b64d6472bf82741d6352834c binary_op
hash vh1:94379740760d36d69edb77007ceec67439899cc4c713479f0cacc68ae12ef315 digit_precedence
hash vh1:a292188dd41f811330f7855640fa09703d90349fa5450aead8c265c9858b3cd6 operator_chains
hash vh1:b6e92e09504a49436a1af761bab525cc1a963ba8c01e5215e594b2633b73005a at_pipe
hash vh1:bd3a0d05fc04c061eaf3abf47d01c0a5fa87f542216577c248f9c282d84f1226 retired_pipe
hash vh1:6d0435b68acb35b6e3a4a49c1436489446f9102a7c244492dc2f452cc2119652 retired_try
hash vh1:dfdc64dddc433afd8cf6240d1a76403ce1192ec21376f075373289c3d87ce2b4 retired_composition
hash vh1:c743c7a20a8c243eab744dbf29c853453d6e4e8447bfb947c2dfe9ef0747bdc8 retired_coalesce
hash vh1:783aeb17695d1afba501c74be5b51337934c96c48185471bd8e6d9f7c1f6d544 refused_turbofish
hash vh1:932007472ab2671737776954dcba571b1b47b398a8c57b91e7c374a5a37e7267 retired_catch
hash vh1:8a83813cb7aa34bc6a3948d47826360ffe98c3d948aacf6553f0f5eca0d9a0a3 parse_expr
hash vh1:fe1dd8bb4b1ffb851c9195f179591f551a187fa740e595d6432f6d6e26eefb06 parse_spine
hash vh1:38af4b4a52c8c2387367ef4460b8e81ea1e1a5550954ea405415e983eefa13a3 postfix
hash vh1:ee9607de0f0d638bdb11d336a42f99819f6ef4bbb85e1eca8068ebce7e0ba8dd MODE_NAMES
hash vh1:7586ead16906c8b6cee87e556d3afd3ad9db32c7a61f1be2c53c595bb53c14ef prefix
hash vh1:822675877facd64f18f7705fa2eba337ee42b9a07c178c15dee922454b7673b9 opens_a_bare_lambda
hash vh1:c8a6727c429a2a3bfa1ece1c7ca6ad1d6bff66cb49fc271832552619389c6f5e starts_an_argument
hash vh1:539556195adcc297ff31a76be1e6817c17cdbd954ba68a8e61bfd11ea33365e4 word_ahead
hash vh1:d4a30f25d312966ebf8ae10bd0231f16fc486c15d00106de3f053f0e3cef2a95 starts_an_operand
hash vh1:f36bfb60708c7bbe0437df38dc33afd630a14bc8b129abde913e8854b42b698d word_power
hash vh1:5a236e07c455772eaa435d4a8b98d907128424e65198f246a5eb8eee29923ff9 starts_argument
hash vh1:2310372af6e0e058b499904949479879b045749b5d9f7aefd514086862ab6559 unary_op
hash vh1:543aa6d8742a492dbe912c6ba73508fca641ecfe83430b52cba572f2d8d5653f user_rung
hash vh1:c95d0312d033ea7b4041082f45b079454b1e91b1dba0218bf202bdb157d53464 opens_a_borrow
hash vh1:d8e7842ce4766ba9cc8624a435eee3bdd5c6faac7bd38889ecf7b74a7a7bedfa opens_a_hole
hash vh1:7bcf86129baf6247ee7b60b5921ec6a65d6b77f2982aecdd1cda404c2198b302 hole
hash vh1:d3bfdc7997a54bd52664c948c67733c9f41b0ea4a3d9043bb2a28854af61e112 opens_a_list_argument
