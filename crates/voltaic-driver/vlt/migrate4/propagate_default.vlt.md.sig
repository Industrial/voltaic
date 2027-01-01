# voltaic interface 1.0 — generated, do not edit
edition 4.0
default_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
attribute : &str -> bool @ line shared
gap_is_code : &Path -> &[&str] -> usize -> bool @ path shared, lines shared, at shared
without : &[&str] -> usize -> bool -> String @ lines shared, at shared, gap shared
PROPAGATE_DEFAULT : Rewrite
hash vh1:2e7ef8e72c0a46053c285e40a621444342c68c553842ff1826092aa45b550b81 PROPAGATE_DEFAULT
