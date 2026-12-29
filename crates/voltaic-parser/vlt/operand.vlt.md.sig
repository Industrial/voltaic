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
hash vh1:f2d51a733250b458bcd0454f9e3f4e558b1473fab43124c582f5a033d7c17047 assign_tail
hash vh1:1ef8f3c19a202f1d406c60a540b750e5b958b5915d076fe9345bcfc61f0fa34b binary_construction
hash vh1:8bcbd48c4534e70fc3e2c2db56afac88bbe7994885ed342b863ed7f4425ac0f3 braced
hash vh1:4b6c6beaa26c914b8bfbe369c2b7471787f22021142a4bbf390819863fb3d2e1 bracketed
hash vh1:7c304ee44d14078558d883346e5abf5fe162eb64414ba9613c37ae51c0b43d60 byte_literal
hash vh1:cec69a80307a664ab2178076276a66e0928c20025414a8c401e6dab26a46587b compound_assign
hash vh1:b64ceb52cf1bde81e031aa6c4b32900fd0e1066c08cd2a3a814f774ad6d16d5a constructor_path
hash vh1:cac3f31bcbfc9a0f7398c2c06084f41ea9668a35e5313e3ef789ca6cef62fffa field_init
hash vh1:7006dcebf48a53962d817c9c261d98b1cfda547be79f5f6f3b6eca717b6a8b72 interpolated_string
hash vh1:74abe1574348f53dc5c2424307941753129d1030fc800d034c8e35b6c0998796 lambda
hash vh1:3394774c4e6d71ab14c09bf733acdb1bbef109e8762d7b770f3ad783fa1bf807 bare_lambda_arrow
hash vh1:bb4394c2d942e9d5ff7008a6c7dec454377295e63329185f5f065678520f2802 handler_head
hash vh1:bd8536b919f8b149f1b7e4302abb44df50fc7b4e877cbb9c75eed9464ebf3dd0 handler
hash vh1:9f0f344ddeed46fd1e4e8cff6f91b127a12f6b972055b25d2d9d9b5e98e282fe macro_call
hash vh1:b2dbc5979bfc01bbc9797fdc84d03985f71d7ff5425fbdf241e74676925e8c81 method_call_syntax
hash vh1:4f0d882a6e73f392b242cebbb2f2261199731a8557d2094a4eb98f112d148276 MethodContext
hash vh1:2bd907f13bef6003841eae17c91e9e7f352527374124e8ecf4349d453890c9bc MethodContext::reserved
hash vh1:5c8baee0b489542ffd658e449e9474673ab1e03060b6d088af903e6f184e013e MethodContext::for_class
hash vh1:4db7305236ca8b678f90e929bbc49db99110eed684f71ef122e6895c8e43e642 MethodContext::for_instance
hash vh1:e62bc80d44e5aee50db2952dcea70ef0e0d88b04281dfda9f403d043a985055e opens_a_section
hash vh1:f0acffd3577f5b09c327ee7e4e06b256bef816896f7f65c325c748220a00ca5e opens_an_over
hash vh1:337c30c4cb10b9c797a195dfda540889cd95c90b1a970c591bafbc315ae97c67 opens_a_par
hash vh1:43d1431ad7a4505bcdc0c738710d237fd97c558b187ab3594721412900fffd53 parallel
hash vh1:cf662d012f41378d49e637a67f62d1aff2b5ba39d882de1ab28a831820dc8bf0 optional_chaining
hash vh1:82441f21a00b3e6d32284cae622acf7828ccbffb0a6e90756543b53b78a3cbc7 over_update
hash vh1:962c9753c64fe7f44bc7a20013d754c6e0a3c09a7a0af5d726dbefd39375d7bd path_or_ident
hash vh1:72401396650e6ffaa46e44c7f99a8e3ea51b24c1c7f754fc9ace6749d44e5d2a pipeline_section
hash vh1:50e20c5288013f2d1845a640bb945f471509bbcb7503c987a307903c757b6919 range_or_literal
hash vh1:b9a801ce7c01078284601f1e70e3526250ba0fa1b9397c73be8e44180cdb6c20 is_receiver
hash vh1:c865285d0a185a49ccab60bc92fe969ed0ce633f76b8bc9c0ccc5b7e874b1627 receiver_name
hash vh1:eed877f07cb4e62ae0643ea180c1b697becd98829567b1a84bc6ae985072be66 receiver
hash vh1:827516348c415390925365a11a53a69e3ae5fdb498fb53fb70232cdffcccb8b0 receiver_text
hash vh1:809b1cb84afdd2313a002d8c19fb086ff86c581994bd5d6dbc81b6e095c8d614 record_literal
hash vh1:045a3f3f8c49bb521dc4dc3e4fa74c630030ebaeeb67ba2110180955547790e6 section
hash vh1:6b60993463cc46fa38607e76133fd79d826433711c99f332a4649c32d6c2f291 try_await
hash vh1:7f17d7c217e552d3d0817c53c51617fc006388ef1272ecb068755673c0ad4d66 ungrouped
