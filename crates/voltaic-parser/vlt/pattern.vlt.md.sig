# voltaic interface 1.0 — generated, do not edit
edition 4.0
pattern : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p owned
starts_a_receiver : &Parser -> bool @ p shared
names_a_type : &TokenKind -> bool @ __vlt_a0 shared
receiver_pattern : &mut Parser -> usize -> Result<Pattern, ParseError> ! fail ParseError + panic + diverge @ p shared, start owned
names_its_type : &str -> bool ! diverge @ text shared
is_type_argument : &str -> bool @ arg shared
pattern_test : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared
byte_order : &mut Parser -> voltaic_diag::Code -> Result<voltaic_ast::ByteOrder, ParseError> ! fail ParseError @ p shared, code shared
binary_pattern : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut tail + panic + diverge @ p shared
bit_value : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError @ p shared
pattern_alt : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared
pattern_alt_item : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared
starts_a_ref_pattern : &Parser -> bool @ p shared
is_binder_name : &TokenKind -> bool @ __vlt_a0 shared
ref_pattern : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError @ p shared
pattern_app : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared
pattern_series : &mut Parser -> &TokenKind -> Result<Vec<Pattern>, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared, close shared
head_patterns : &mut Parser -> Result<(Vec<Pattern>, Vec<Refinement>), ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared
opens_a_refinement : &Parser -> bool @ p shared
record_pattern : &mut Parser -> String -> usize -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared, head shared, start owned
starts_a_pattern_argument : &Parser -> bool @ p shared
hash vh1:a74b9aa3f3fc847d92ede9d9094a940882d8f791587f433c066b4be9b2c2202a pattern
hash vh1:15d00a272f54cd4ef07924f0448906778797889e6f2dadfb82f6e70742782c17 starts_a_receiver
hash vh1:439ec41d72c53aba6b8acd9a98a50afa74d813bf50a496650d9408ecf85943c0 receiver_pattern
hash vh1:fad11bcfd8fef0de025e2505b70e226ae7e7e7b702dff6e83aa78a037b7ae922 pattern_test
hash vh1:e283706c6fc47fe1660f2e6163702de6bf92a5908f081944b82bbaa51f9c1b86 byte_order
hash vh1:a506c0315ec04a105c5649a822ef6ca63fa1e5318987e62d7981232462f816e2 binary_pattern
hash vh1:665171725d7bb8a481e4265efe8710fee3e83602a4b2654d46613fa419e39d67 pattern_alt
hash vh1:02193b6b5320260b0b1f7a0f278d34c5cd1b6e1161b1c880153c5ebe22fdd407 pattern_app
hash vh1:1055e3d3dd00873307d557bb919a89d20f2dec94797fbcc6b50252d5173aab17 pattern_series
hash vh1:6efb4b058a8323e4c29041e7339c94ec37b9b06bb50b78c97452f9e874f767fc head_patterns
hash vh1:8c189a374753ef08708bd6354846bf1b3dcbac00639e604be61bd4465dfda597 record_pattern
hash vh1:ef2b123d410bb3afb97e5ec6457d6127878b7206f975ee013d9eb9f44e299784 starts_a_pattern_argument
