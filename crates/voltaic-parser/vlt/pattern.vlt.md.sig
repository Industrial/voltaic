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
hash vh1:e54bdc69a85211f1d7a362bdc7b3e0ecab13faafb4ce96d817046c37db234a78 pattern
hash vh1:15d00a272f54cd4ef07924f0448906778797889e6f2dadfb82f6e70742782c17 starts_a_receiver
hash vh1:3671c850612f582677cc91127509c4581ed989648b05480ffe83abd166575bd6 receiver_pattern
hash vh1:c58acc0acddb921bef71457e7a25ee56a1b688769f4adfce7295290619cad84d pattern_test
hash vh1:e283706c6fc47fe1660f2e6163702de6bf92a5908f081944b82bbaa51f9c1b86 byte_order
hash vh1:fff3054dd7152260759d1fb2a98de84a68a703ba42cd00050e590264e9265ab9 binary_pattern
hash vh1:18a4d6b260d0c76152b8582a2c3ac56a7af23586297544e121657e4f180b5a15 pattern_alt
hash vh1:4984caf195750000121e49100b97d3dfa45742179e4c873217a6f9106bb2aca4 pattern_app
hash vh1:0fcf223d33f909e2db137e2504015944fe696c32da0623e03bbfd0b96621f7c6 pattern_series
hash vh1:fc39806d7b1a7b4581cdaaedef1983c6bfff8daa03f637fa6992dd409ceafd40 head_patterns
hash vh1:2220c3dc04d93a3b0966c12bbe7a6c402043cbc8197265adb53e3fd8158bf526 record_pattern
hash vh1:ef2b123d410bb3afb97e5ec6457d6127878b7206f975ee013d9eb9f44e299784 starts_a_pattern_argument
