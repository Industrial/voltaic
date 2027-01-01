# voltaic interface 1.0 — generated, do not edit
edition 4.0
imports_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut found + mut inside + mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text + diverge @ files shared, dry_run shared
thinned : &Path -> &str -> (String, usize, usize) ! mut found + mut inside + mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text + diverge @ path shared, source shared
tried : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
spelled_in_opaque_text : &str -> &str -> bool ! mut found + mut inside @ text shared, name shared
first_upper : &str -> bool @ word shared
nth_import : &str -> usize -> Option<String> ! none @ text shared, n shared
split_import : &str -> (String, Vec<String>, bool) @ line shared
trial_text : &str -> usize -> &str -> &[String] -> bool -> String ! mut seen @ text shared, nth shared, prefix shared, rest shared, braced shared
import_line : &str -> &[String] -> bool -> String @ prefix shared, rest shared, braced shared
hash vh1:4ed37f1df7c8164639338e1a8aedc680e5240925c78cf6cac4c74e842b9f6891 imports_command
hash vh1:0d61a194fb41fbb8ec0aa5e9fc3c65d89957181b2d8866ffe98cc9d13f9ee975 thinned
