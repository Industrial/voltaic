# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:c028d989bc37b6ca97906d673a9b337739388f1e8d1fdc38e793215df243b885 pattern
hash vh1:5d42e8581f6e6507b7ed79174d5e67420aed109719fddcdc7869711d3303354a starts_a_receiver
hash vh1:dea2f656ddd9c9d7993b467679261280bea281a6945ddabe9b47d1032cbaace4 receiver_pattern
hash vh1:45edc704e8dbc0817e679778c0429fec754ffa9e7ae5a4849f7ae7a931cb9e8d pattern_test
hash vh1:692b05722963932c7738549444a1f6290421083b34531a2adf5dae17ec3daec7 byte_order
hash vh1:779729bfbb49a3932c4a28a9eb8501fd305e6ab390a681534862d12cc41c28b7 binary_pattern
hash vh1:2ce62d9c4cd572784f1a870f089c6bbbefbe1f8c99f2f60399646e34ba33126f pattern_alt
hash vh1:22c462e1fe65af7f44a25c1282f54568794e39e008ea9456aacbca7d19a80a07 pattern_app
hash vh1:560702822f78de28862496e8b07f7ae04663804e4930a1b87e9dc135d2652d43 pattern_series
hash vh1:6314dd1289d648d0e1bdc1797621fa231c4137fa50a9f6dddc8c0e2e1f6b7bd4 head_patterns
hash vh1:4152ed2329109522dc302d1a3f4177ac7ae0c420252bf8f563ef9a0512af4de0 record_pattern
hash vh1:a07f2a0ceadf6c1a004c632d27a5b748a0d7f284b9e68de6911c097043064ab4 starts_a_pattern_argument
