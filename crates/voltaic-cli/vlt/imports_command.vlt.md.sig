# voltaic interface 1.0 — generated, do not edit
edition 4.0
imports_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut inside + mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text + diverge @ files shared, dry_run shared
thinned : &Path -> &str -> (String, usize, usize) ! mut inside + mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text + diverge @ path shared, source shared
tried : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
spelled_in_opaque_text : &str -> &str -> bool ! mut inside @ text shared, name shared
first_upper : &str -> bool @ word shared
nth_import : &str -> usize -> Option<String> ! none @ text shared, n shared
split_import : &str -> (String, Vec<String>, bool) @ line shared
trial_text : &str -> usize -> &str -> &[String] -> bool -> String ! mut seen @ text shared, nth shared, prefix shared, rest shared, braced shared
import_line : &str -> &[String] -> bool -> String @ prefix shared, rest shared, braced shared
hash vh1:953e75c0337cf830ec4cbced558b2ba7f8b316018746f7db9d59ca03e27c6179 imports_command
hash vh1:435ce9bf0632a9f694470a2a6a6958837e25667231d7855c9bedd249f2655ea6 thinned
