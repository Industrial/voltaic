# voltaic 2 signature sidecar — generated, do not edit
imports_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text @ files shared, dry_run shared
thinned : &Path -> &str -> (String, usize, usize) ! mut j + mut kept + mut left + mut nth + mut removed + mut seen + mut text @ path shared, source shared
tried : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
first_upper : &str -> bool @ word shared
nth_import : &str -> usize -> Option<String> ! none @ text shared, n shared
split_import : &str -> (String, Vec<String>, bool) @ line shared
trial_text : &str -> usize -> &str -> &[String] -> bool -> String ! mut seen @ text shared, nth shared, prefix shared, rest shared, braced shared
import_line : &str -> &[String] -> bool -> String @ prefix shared, rest shared, braced shared
