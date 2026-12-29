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
hash vh1:f74c9de2077477ca46b317a30e762f2fc543f0090a43d2207065a387f2f6731b imports_command
hash vh1:7c8fe8b0f015be0915cf7bdccb8bcf0fedd456a4e90b3ada2e3af7d4e02587a4 thinned
