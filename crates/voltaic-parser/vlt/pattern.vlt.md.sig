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
hash vh1:8d7c5e23c177fcf40d141538852fc476c5b920de60310ebfbfc2edeb7e9b3759 pattern
hash vh1:15d00a272f54cd4ef07924f0448906778797889e6f2dadfb82f6e70742782c17 starts_a_receiver
hash vh1:439ec41d72c53aba6b8acd9a98a50afa74d813bf50a496650d9408ecf85943c0 receiver_pattern
hash vh1:0ae7f514c351b8bdd554726090d27da90bd0692dac21c6efb987c99e920722eb pattern_test
hash vh1:e283706c6fc47fe1660f2e6163702de6bf92a5908f081944b82bbaa51f9c1b86 byte_order
hash vh1:a506c0315ec04a105c5649a822ef6ca63fa1e5318987e62d7981232462f816e2 binary_pattern
hash vh1:2f4e964cabb65593bd570723d543efdc7aba77f6212dffe10348db04b011c239 pattern_alt
hash vh1:bda2428f13f80019464e0cdb6b82177c380ce9ae6118a512ef3c30fb02613d7c pattern_app
hash vh1:5bc9bbf10b85c474b4f38752e9e60c0d9b925ef91283c10117a26a78db57d709 pattern_series
hash vh1:0c8f02716f60f4f3050d098471bff03891f2b9449b862bddcd2b747497232f9e head_patterns
hash vh1:feea6eccf11650ffce685fb1962714097d4341125a210823cab9d30b6a764a60 record_pattern
hash vh1:ef2b123d410bb3afb97e5ec6457d6127878b7206f975ee013d9eb9f44e299784 starts_a_pattern_argument
