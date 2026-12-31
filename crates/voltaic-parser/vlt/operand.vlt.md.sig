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
hash vh1:457982277af3296b79493d991888651bd13f8ca7b375de2ae5344e0481b1fa51 assign_tail
hash vh1:766b63f67bda2fa59ff62a1d81a8dcfdc9519cd8679574766ba88076e1f1806c binary_construction
hash vh1:9f384023a043dc5283ff47e82844c0f4eb4aff3cfe6ac63bfefa430fec5505c8 braced
hash vh1:b2a78cda2963c28c5e99ae186e453a430774133a7739141eea9f9cd9e0615df5 bracketed
hash vh1:7c304ee44d14078558d883346e5abf5fe162eb64414ba9613c37ae51c0b43d60 byte_literal
hash vh1:6cfa60177c10f65881085f7ee078c509c5041b4262df1172c66da8c6e1b7fb27 compound_assign
hash vh1:6e29f23ad40da665f351efe4e6e97970f0b5132c8afef252a51991ab0ff8d8fc constructor_path
hash vh1:84835722b7a9a704dbc2f431344a55ca3e03192c63295de5fb98bda4461b7d5e field_init
hash vh1:d4ffe18c342ef4057eed003ec69f951780092c7d0c4aec08453a30001ba64c25 interpolated_string
hash vh1:a81df8e88b1a04c66aa61f54bd65f4c58428c8790961e4cf7baebe0cac37123e lambda
hash vh1:f2f186612b76dc8bc88663432268e5886fa578dd7283a8d04c3b9016e88eb9fb bare_lambda_arrow
hash vh1:bd05344ca2a90dab5583b3f1ba3c423c583f13aa3bc800d468dfb583079602a2 handler_head
hash vh1:abd490a0b16e043337bed66f033ca8bcdf16c8476ca4580897ce7f3da8b6dfba handler
hash vh1:71b10d53f19f11b9877c6863a177e45675d0bf051948f2c7ad024a17f9cddece macro_call
hash vh1:b2dbc5979bfc01bbc9797fdc84d03985f71d7ff5425fbdf241e74676925e8c81 method_call_syntax
hash vh1:4f0d882a6e73f392b242cebbb2f2261199731a8557d2094a4eb98f112d148276 MethodContext
hash vh1:2bd907f13bef6003841eae17c91e9e7f352527374124e8ecf4349d453890c9bc MethodContext::reserved
hash vh1:5237a6febe7bd662d2c2b3ede07cbbce83d350da4fd03f1fd22b28e272050d04 MethodContext::for_class
hash vh1:4db7305236ca8b678f90e929bbc49db99110eed684f71ef122e6895c8e43e642 MethodContext::for_instance
hash vh1:e62bc80d44e5aee50db2952dcea70ef0e0d88b04281dfda9f403d043a985055e opens_a_section
hash vh1:e2702b42dcc97c6fc335ca0f7054af204a210475bdd2b21f007c3776b4dbbf94 opens_an_over
hash vh1:78c109ef3ec77935b037f6ee19cadb5022cbc434afa3b5fa262ef383e2238dcc opens_a_par
hash vh1:b4ce7bc229d2c8a233a7fc36c7c53dd545c3baa8aa8a92448c0904652a4b84de parallel
hash vh1:cf662d012f41378d49e637a67f62d1aff2b5ba39d882de1ab28a831820dc8bf0 optional_chaining
hash vh1:9f875c254cd52f48b9f99f09f3c34dec7b7498ecdac62d4aa28cfad17b4cfeed over_update
hash vh1:8e9e24f3c4d7c15436b6b055b4e1fad51a8c7ddf516a8676fc562ada3dff285e path_or_ident
hash vh1:72401396650e6ffaa46e44c7f99a8e3ea51b24c1c7f754fc9ace6749d44e5d2a pipeline_section
hash vh1:aca517b3c8d5a39b902f27aa713c6d10d5af734acdb336cd07f9213d0a4d4a93 range_or_literal
hash vh1:f2f49ac350d1a4136a595da30db9fadc010a37e3d455586b69e468e7bcd89dc3 is_receiver
hash vh1:f285b272dfb024fa4f5332133a0b15bccfc193d919584517fbb6c632414ac5a9 receiver_name
hash vh1:6df9bfe148af8c33f97dadab8a89f190735a694bf0bd49453366db4358bc2af4 receiver
hash vh1:560662f5b11a88ee12a73a7d576d91a1a7a8c2544463d384a1d249e61b0c8599 receiver_text
hash vh1:e4abc13c887519081f2f68796d74f66d6c1b08cce6461421f3d7b9d4c9364a36 record_literal
hash vh1:7b53cba49fbdf2414af5d605b377e1d02ef64dd695f340194fab869b35d11333 section
hash vh1:d97f05f79c4cd6447bf63fc3fe40e3745a18f184ef9f9488fcd266333e1dbe89 try_await
hash vh1:1dbc7b671b0c5479aa5d18a53183719121027f1b3f5afc13d297f71d59b062ae ungrouped
