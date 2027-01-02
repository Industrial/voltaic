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
hash vh1:02e8b884bc9d5336b568e3195c8423aceec9ff545baebb0f0ac684ead9d9a250 imports_command
hash vh1:74d28025cc56d40e09bedd142e58173612316f33e02792598ba00a2a674e980e thinned
