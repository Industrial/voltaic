# voltaic 2 signature sidecar — generated, do not edit
propagate_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut added + mut all + mut kept + mut text @ files shared, dry_run shared
reified : &Path -> &str -> (String, usize, usize) ! none + mut added + mut all + mut kept + mut text @ path shared, source shared
spelled : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, wrapped shared
tried : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
