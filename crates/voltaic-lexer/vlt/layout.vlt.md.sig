# voltaic interface 1.0 — generated, do not edit
edition 4.0
dedent_block : &str -> String @ body shared
lex_fragment : &str -> usize -> Result<Vec<Token>, LexError> ! fail LexError + mut t + mut trivium @ src shared, base shared
hash vh1:fd3d2747561680ac9cfbe1908c9d9448c082c715751708436521101a57fd4f00 dedent_block
hash vh1:1331fa9a841071b7714dcbae448c5f4b7ee707c743e0352fc527d28ede72bd91 lex_fragment
