# voltaic interface 1.0 — generated, do not edit
edition 4.0
default_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
attribute : &str -> bool @ line shared
without : &[&str] -> usize -> bool -> String @ lines shared, at shared, gap shared
PROPAGATE_DEFAULT : Rewrite
hash vh1:3adcdfa1a20ce41d490db8dbe5b193f8400edfa94e0473112b0606e0b75cb431 PROPAGATE_DEFAULT
