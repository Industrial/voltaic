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
hash vh1:cfda6659baf7a61ebf7f77c5f82ac0d0715c9c8f9daa24c0d5e44a87c502c110 pattern
hash vh1:15d00a272f54cd4ef07924f0448906778797889e6f2dadfb82f6e70742782c17 starts_a_receiver
hash vh1:df91efc0338da1c4f575ee1ebe26a38d23c03616f09707da9b16165a526fd942 receiver_pattern
hash vh1:c984911b316ad01c4657e1a377dcf5cf1f16d4bed1016caa5de1a208bcd83093 pattern_test
hash vh1:e283706c6fc47fe1660f2e6163702de6bf92a5908f081944b82bbaa51f9c1b86 byte_order
hash vh1:000cc49c51a394b1c1fb92a7e425a457cd0b9e438f2743ea4ecbefa61eadda09 binary_pattern
hash vh1:5b7086b31d6a7cb313cb380080cbe674860dc2c004c9d32f243f9abbbcd5d944 pattern_alt
hash vh1:7f9b67d9f390ac9207e5072fa22aee13324b4bef62422c54596efa0c0a50b07b pattern_app
hash vh1:3f9e30e95a82585858fd415fffc25cbb9896663c16e53b467a05b975de348e36 pattern_series
hash vh1:2c6e3b20d82a8cbe3d047c74821dc7f56b85e08dae04eb427303e904726fa193 head_patterns
hash vh1:bdeec2d7efb32c4a246e61cf42a049aca041cef5a42c065174917dc6567476cc record_pattern
hash vh1:ef2b123d410bb3afb97e5ec6457d6127878b7206f975ee013d9eb9f44e299784 starts_a_pattern_argument
