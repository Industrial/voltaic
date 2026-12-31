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
hash vh1:439d3aaf54e0185ee386f3218bdd18dc35a0adea99a5c41fd219729649b6a7c7 assign_tail
hash vh1:2b31e29bce489c5f33f4369fad3795716d11029bf420b1d86c09f0a0516cc52a binary_construction
hash vh1:720d600bbd5ed1f2dd0644f7e8c571782d9562ca95aca070f20d5d3ac97c9edb braced
hash vh1:82869b83c658e9166de63c04412cd339376abfee68c365a288f5dcdb1571d13f bracketed
hash vh1:7c304ee44d14078558d883346e5abf5fe162eb64414ba9613c37ae51c0b43d60 byte_literal
hash vh1:6cfa60177c10f65881085f7ee078c509c5041b4262df1172c66da8c6e1b7fb27 compound_assign
hash vh1:388cba9eb30d963e5359052bbd9cf80de0f1e273bf78873a3def3d958dd4a2c5 constructor_path
hash vh1:e751f98248cf8a487394c87bbded95e9f61649345258eb645102915599e6d90a field_init
hash vh1:a27863372753e9607bd08acc5d5b49b8401b0c815ff53038bc2ea3babf819341 interpolated_string
hash vh1:b8040477ec5b3e8e49cb55c0ac56142d14dfad140b74c03b42a75feecc5f6d62 lambda
hash vh1:f2f186612b76dc8bc88663432268e5886fa578dd7283a8d04c3b9016e88eb9fb bare_lambda_arrow
hash vh1:bd05344ca2a90dab5583b3f1ba3c423c583f13aa3bc800d468dfb583079602a2 handler_head
hash vh1:fa83b1f03cf52a9fe6d98643965537a5d39b9a6902b2f1566b913b026eba298d handler
hash vh1:89170b9fc8875197971283ec9fcd7e03aeff22a83f4284fa42fecab0a0ed50d8 macro_call
hash vh1:b2dbc5979bfc01bbc9797fdc84d03985f71d7ff5425fbdf241e74676925e8c81 method_call_syntax
hash vh1:4f0d882a6e73f392b242cebbb2f2261199731a8557d2094a4eb98f112d148276 MethodContext
hash vh1:2bd907f13bef6003841eae17c91e9e7f352527374124e8ecf4349d453890c9bc MethodContext::reserved
hash vh1:5237a6febe7bd662d2c2b3ede07cbbce83d350da4fd03f1fd22b28e272050d04 MethodContext::for_class
hash vh1:4db7305236ca8b678f90e929bbc49db99110eed684f71ef122e6895c8e43e642 MethodContext::for_instance
hash vh1:e62bc80d44e5aee50db2952dcea70ef0e0d88b04281dfda9f403d043a985055e opens_a_section
hash vh1:e2702b42dcc97c6fc335ca0f7054af204a210475bdd2b21f007c3776b4dbbf94 opens_an_over
hash vh1:78c109ef3ec77935b037f6ee19cadb5022cbc434afa3b5fa262ef383e2238dcc opens_a_par
hash vh1:b978a9a94a54c75f8d020e675197f3d9c75e32d7623df728f28fae9645fa2c3f parallel
hash vh1:cf662d012f41378d49e637a67f62d1aff2b5ba39d882de1ab28a831820dc8bf0 optional_chaining
hash vh1:51963ad799cd612c12eea9894a32ca08ad372260cbff760366acaaf2c9cf77b2 over_update
hash vh1:9793f00aaceffc7b186a8823594d41d09b027a01812c4b2b6d1173e20e448895 path_or_ident
hash vh1:72401396650e6ffaa46e44c7f99a8e3ea51b24c1c7f754fc9ace6749d44e5d2a pipeline_section
hash vh1:aca517b3c8d5a39b902f27aa713c6d10d5af734acdb336cd07f9213d0a4d4a93 range_or_literal
hash vh1:f2f49ac350d1a4136a595da30db9fadc010a37e3d455586b69e468e7bcd89dc3 is_receiver
hash vh1:f285b272dfb024fa4f5332133a0b15bccfc193d919584517fbb6c632414ac5a9 receiver_name
hash vh1:6df9bfe148af8c33f97dadab8a89f190735a694bf0bd49453366db4358bc2af4 receiver
hash vh1:560662f5b11a88ee12a73a7d576d91a1a7a8c2544463d384a1d249e61b0c8599 receiver_text
hash vh1:b75d4a968c882beef84f105602752ecc7af2755600ee1ce6f043d203f06301b4 record_literal
hash vh1:a1d609c28893b939e5e35db3f62602289735484c663647a15348ac4d687f030c section
hash vh1:0d6c28fd910f80e5dea6a7ec0e443502b7d8509c39b51f910cb3f006a660e1f2 try_await
hash vh1:1dbc7b671b0c5479aa5d18a53183719121027f1b3f5afc13d297f71d59b062ae ungrouped
