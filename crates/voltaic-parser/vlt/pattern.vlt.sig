# voltaic 2 signature sidecar — generated, do not edit
pattern : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p owned
starts_a_receiver : &Parser -> bool @ p shared
names_a_type : &TokenKind -> bool @ __vlt_a0 shared
receiver_pattern : &mut Parser -> usize -> Result<Pattern, ParseError> ! fail ParseError + panic + diverge @ p shared, start owned
names_its_type : &str -> bool ! diverge @ text shared
is_type_argument : &str -> bool @ arg shared
pattern_test : &mut Parser -> Result<Pattern, ParseError> ! fail ParseError + mut rest + mut tail + panic + diverge @ p shared
byte_order : &mut Parser -> voltaic_diag::Code -> Result<voltaic_ast::ByteOrder, ParseError> ! fail ParseError @ p shared, code owned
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
