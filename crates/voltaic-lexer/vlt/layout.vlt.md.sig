# voltaic interface 1.0 — generated, do not edit
edition 4.0
dedent_block : &str -> String @ body shared
lex_fragment : &str -> usize -> Result<Vec<Token>, LexError> ! fail LexError + mut t + mut trivium @ src shared, base shared
hash vh1:fd3d2747561680ac9cfbe1908c9d9448c082c715751708436521101a57fd4f00 dedent_block
hash vh1:a9dd6159c4ca4ca38be9e0b2ab7cd5ba0adc9f5038b8ae282e755d803d63e904 lex_fragment
