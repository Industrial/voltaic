# voltaic interface 1.0 — generated, do not edit
edition 4.0
assign_tail : &mut Parser -> Expr -> usize -> Result<Expr, ParseError> ! fail ParseError @ p shared, target owned, start owned
is_place : &Expr -> bool @ __vlt_a0 shared
binary_construction : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut at + mut tail + panic + diverge @ p shared
construction_refusals : &mut Parser -> &[BitValue] -> Span -> () ! mut at @ p shared, fields shared, span shared
braced : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + panic @ p shared
bracketed : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + panic + diverge @ p shared
byte_literal : u8 -> String @ value shared
compound_assign : &mut Parser -> Option<BinaryOp> ! none @ p shared
ident_at : &Parser -> usize -> Option<String> ! none @ p shared, n shared
constructor_path : &mut Parser -> Option<String> ! none + mut reach + mut taken + diverge @ p shared
separates_a_path : &Token -> bool @ t shared
field_init : &mut Parser -> Result<FieldInit, ParseError> ! fail ParseError @ p shared
interpolated_string : &[StrPart] -> Span -> &mut crate::unit::UnitTable -> &mut Vec<crate::label::LabelUse> -> Result<Expr, ParseError> ! fail ParseError @ parts shared, span owned, units owned, labels owned
lambda : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut at + mut depth + panic + diverge @ p shared
bracketed_parameter : &mut Parser -> Result<Param, ParseError> ! fail ParseError + panic @ p shared
bare_lambda_arrow : &[Token] -> Option<usize> ! none + mut at + mut depth + diverge @ toks shared
handler_head : &Parser -> bool @ p shared
handler : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + panic @ p shared
lambda_ladder : Expr -> Expr @ body shared
macro_call : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut tight_through + diverge @ p shared
method_call_syntax : &str -> Span -> ParseError @ name shared, span owned
reserved : MethodContext -> Vec<String> @ it shared
for_class : &[Ident] -> MethodContext @ params shared
for_instance : &[&str] -> MethodContext @ names shared
opens_a_section : &TokenKind -> bool @ __vlt_a0 shared
opens_an_over : &Parser -> bool @ p shared
opens_a_par : &Parser -> bool @ p shared
parallel : &mut Parser -> usize -> Result<Expr, ParseError> ! fail ParseError + panic + diverge @ p shared, start owned
draws : &Qualifier -> bool @ __vlt_a0 shared
optional_chaining : Span -> ParseError @ span owned
over_update : &mut Parser -> usize -> Result<Expr, ParseError> ! fail ParseError + mut at + mut depth + panic + diverge @ p shared, start owned
path_or_ident : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut tight_through + diverge @ p shared
pipeline_section : &str -> Span -> ParseError @ name shared, span owned
broadcast_section : BinaryOp -> Span -> ParseError @ op shared, at owned
range_or_literal : &mut Parser -> String -> Span -> Pattern @ p shared, lo owned, span owned
is_receiver : &Param -> bool @ param shared
receiver_name : &Param -> String @ param shared
receiver : &mut Signature -> () ! mut ? + mut sig @ sig unique
receiver_text : &str -> Option<String> ! none @ ty owned
record_literal : &mut Parser -> Expr -> Result<Expr, ParseError> ! fail ParseError + mut base + panic + diverge @ p shared, head owned
opens_a_construction : &Parser -> bool ! mut at + mut depth + diverge @ p shared
section : &mut Parser -> usize -> Result<Option<Expr>, ParseError> ! fail ParseError + mut at + mut depth + panic + diverge @ p shared, start owned
placeholder_ahead : &Parser -> bool @ p shared
closes_trailing : &mut Parser -> bool @ p shared
try_await : &mut Parser -> Result<Option<Expr>, ParseError> ! fail ParseError + panic @ p shared
ungrouped : &str -> String ! mut depth + mut i + mut top_level_arrow + mut top_level_comma + diverge @ text shared
guard_swallowed : &Expr -> bool ! diverge @ __vlt_a0 shared
MethodContext.vars field
MethodContext.reserved method
MethodContext.for_class method
MethodContext.for_instance method
hash vh1:24d7a570524f44bd3fcf614d3e53b6ae9850a98b2c3215eda5f24d155ccaaf88 assign_tail
hash vh1:af55052e5709acf29ab09aac6af2b9ac3da876a8fd327f65bf1d795f428ffe11 binary_construction
hash vh1:d7f15979f6601aeb35f36a629952d062ec6adc34b5ae945a03ae41fe15182c15 braced
hash vh1:ee94a28baa7887b7da1a84f6bf1ea5719e8d58e5f3ef8f15ee70d7026e3a623a bracketed
hash vh1:7c304ee44d14078558d883346e5abf5fe162eb64414ba9613c37ae51c0b43d60 byte_literal
hash vh1:cec69a80307a664ab2178076276a66e0928c20025414a8c401e6dab26a46587b compound_assign
hash vh1:b64ceb52cf1bde81e031aa6c4b32900fd0e1066c08cd2a3a814f774ad6d16d5a constructor_path
hash vh1:84ba0ac7c0f26cd1015ced4a95a6a74d78c516c3161759a83f93da55fe53188c field_init
hash vh1:4ab7b4a89eb9d3d32d912c2acb518ea61da017efed268c7d2927d03c29ce8f63 interpolated_string
hash vh1:6e0a67157c7e8f0f3394a4df30f5524a27a33a4883f53d381d3dbb9466fb92f4 lambda
hash vh1:3394774c4e6d71ab14c09bf733acdb1bbef109e8762d7b770f3ad783fa1bf807 bare_lambda_arrow
hash vh1:bb4394c2d942e9d5ff7008a6c7dec454377295e63329185f5f065678520f2802 handler_head
hash vh1:d4085ddf0d84a3e1ec8d873b052ea6c26b64c53d17654ea98f5e5a2794d292c1 handler
hash vh1:1fa5b0694061858d3d9b974a18ee3b652d0919e33a2602f13227e0d48d7973a5 macro_call
hash vh1:b2dbc5979bfc01bbc9797fdc84d03985f71d7ff5425fbdf241e74676925e8c81 method_call_syntax
hash vh1:4f0d882a6e73f392b242cebbb2f2261199731a8557d2094a4eb98f112d148276 MethodContext
hash vh1:2bd907f13bef6003841eae17c91e9e7f352527374124e8ecf4349d453890c9bc MethodContext::reserved
hash vh1:5c8baee0b489542ffd658e449e9474673ab1e03060b6d088af903e6f184e013e MethodContext::for_class
hash vh1:4db7305236ca8b678f90e929bbc49db99110eed684f71ef122e6895c8e43e642 MethodContext::for_instance
hash vh1:e62bc80d44e5aee50db2952dcea70ef0e0d88b04281dfda9f403d043a985055e opens_a_section
hash vh1:f0acffd3577f5b09c327ee7e4e06b256bef816896f7f65c325c748220a00ca5e opens_an_over
hash vh1:337c30c4cb10b9c797a195dfda540889cd95c90b1a970c591bafbc315ae97c67 opens_a_par
hash vh1:6b390e98742c339da54a3f6fc9a15eb029f5357a95dd2cac9a630b7504235d34 parallel
hash vh1:cf662d012f41378d49e637a67f62d1aff2b5ba39d882de1ab28a831820dc8bf0 optional_chaining
hash vh1:bdde3cbe76ff4d333bb92d0268d1bf7fd4afbf3ca636990d1f347710c4ccdc26 over_update
hash vh1:962c9753c64fe7f44bc7a20013d754c6e0a3c09a7a0af5d726dbefd39375d7bd path_or_ident
hash vh1:72401396650e6ffaa46e44c7f99a8e3ea51b24c1c7f754fc9ace6749d44e5d2a pipeline_section
hash vh1:50e20c5288013f2d1845a640bb945f471509bbcb7503c987a307903c757b6919 range_or_literal
hash vh1:b9a801ce7c01078284601f1e70e3526250ba0fa1b9397c73be8e44180cdb6c20 is_receiver
hash vh1:c865285d0a185a49ccab60bc92fe969ed0ce633f76b8bc9c0ccc5b7e874b1627 receiver_name
hash vh1:eed877f07cb4e62ae0643ea180c1b697becd98829567b1a84bc6ae985072be66 receiver
hash vh1:827516348c415390925365a11a53a69e3ae5fdb498fb53fb70232cdffcccb8b0 receiver_text
hash vh1:8d083001bd8a2eac267a3e78d3592b75f7e60d41f7e56836947c96f1bbf40f5c record_literal
hash vh1:76c178729b260498f21917a4144a7f97ad9f76b6f9b04a043751a7c7234d2f99 section
hash vh1:233b03aa908b7e27527c1e36a6ed98f8d6aefe8bb59f7f274091ddb1e30fe132 try_await
hash vh1:7f17d7c217e552d3d0817c53c51617fc006388ef1272ecb068755673c0ad4d66 ungrouped
