# voltaic interface 1.0 — generated, do not edit
edition 4.0
dedent_block : &str -> String @ body shared
lex_fragment : &str -> usize -> Result<Vec<Token>, LexError> ! fail LexError + mut t + mut trivium @ src shared, base shared
hash vh1:fd3d2747561680ac9cfbe1908c9d9448c082c715751708436521101a57fd4f00 dedent_block
hash vh1:09fa1e91041b65a4710e79e3e5d18d454f661e89dc1cf30f19a9eff431c6e10e lex_fragment
