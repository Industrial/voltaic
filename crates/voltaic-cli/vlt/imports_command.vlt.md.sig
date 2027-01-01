# voltaic interface 1.0 — generated, do not edit
edition 4.0
imports_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text + diverge @ files shared, dry_run shared
thinned : &Path -> &str -> (String, usize, usize) ! mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text + diverge @ path shared, source shared
tried : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
spelled_in_opaque_text : &str -> &str -> bool @ text shared, name shared
spelled_on : &str -> &str -> &mut bool -> bool ! mut ? @ line shared, name shared, inside shared
first_upper : &str -> bool @ word shared
nth_import : &str -> usize -> Option<String> ! none @ text shared, n shared
split_import : &str -> (String, Vec<String>, bool) @ line shared
trial_text : &str -> usize -> &str -> &[String] -> bool -> String ! mut seen @ text shared, nth shared, prefix shared, rest shared, braced shared
import_line : &str -> &[String] -> bool -> String @ prefix shared, rest shared, braced shared
hash vh1:4551d1c503ba53e2d948bea0e9f1f955ef73e981543114b8b026777957bac22a imports_command
hash vh1:525849c90832a2a123b635fa89f87518fc6309b1fb86feaab806654161178caf thinned
