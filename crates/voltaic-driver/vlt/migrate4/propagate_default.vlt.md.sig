# voltaic interface 1.0 — generated, do not edit
edition 4.0
default_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
attribute : &str -> bool @ line shared
without : &[&str] -> usize -> bool -> String @ lines shared, at shared, gap shared
PROPAGATE_DEFAULT : Rewrite
hash vh1:d2d746085aee25e6e03fa043a27077860b6deaddb191d37c60b8f0de684dfed6 PROPAGATE_DEFAULT
