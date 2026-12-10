# voltaic 2 signature sidecar — generated, do not edit
members_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut at + mut changed + mut moved + mut run @ files shared, dry_run shared
members_one : &PathBuf -> &str -> bool -> Result<(usize, Vec<String>), String> ! fail String @ path shared, source shared, dry_run shared
