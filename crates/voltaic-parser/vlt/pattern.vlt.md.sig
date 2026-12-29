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
hash vh1:82b2d57219a087cf957484187d1e5bf31a6b972fea88e8884492a2ffe8a2d516 pattern
hash vh1:5d42e8581f6e6507b7ed79174d5e67420aed109719fddcdc7869711d3303354a starts_a_receiver
hash vh1:4e162cbd5d0ce0303b0d207d9c5d64bb11914b472889e344220220d8b580fe30 receiver_pattern
hash vh1:396283997e4c1c2ffdec1daed7df1082806a212ad46221a91b1db4f545704814 pattern_test
hash vh1:692b05722963932c7738549444a1f6290421083b34531a2adf5dae17ec3daec7 byte_order
hash vh1:779729bfbb49a3932c4a28a9eb8501fd305e6ab390a681534862d12cc41c28b7 binary_pattern
hash vh1:8c7371bf9f3b92aeebc2b691212809c7e26ac7f4b499fbbe440e87c5178d3dad pattern_alt
hash vh1:3801bd09dda6bb3ffea8e32fdb6ba014734b91294efda8c59c572bb132961fa1 pattern_app
hash vh1:0528b6d1d0834ff08df49c38bdb369a82cade13e84552df05b9790b4ff85e7f9 pattern_series
hash vh1:56a9410a96a6f09dec46c2463f83c441c9397bc6f7fc00994a65c3b611063d6e head_patterns
hash vh1:cafc87131c66e48335f5addb8759734ae83ecddd2566bd57c097502b268175f8 record_pattern
hash vh1:a07f2a0ceadf6c1a004c632d27a5b748a0d7f284b9e68de6911c097043064ab4 starts_a_pattern_argument
