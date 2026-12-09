# voltaic 2 signature sidecar — generated, do not edit
propagate_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut added + mut all + mut dropped + mut kept + mut now + mut sites + mut stayed + mut text @ files shared, dry_run shared
reified : &Path -> &str -> (String, usize, usize, usize, usize) ! mut added + mut all + mut dropped + mut now + mut sites + mut stayed + mut text @ path shared, source shared
chained : &str -> bool @ text shared
marking : &Path -> &str -> Vec<(usize, usize)> -> bool -> (String, usize) ! none + mut added + mut all + mut sites + mut text @ path shared, source shared, found shared, armed shared
dropping : &Path -> &str -> usize -> (String, usize, usize, usize, usize) ! none + mut all + mut dropped + mut now + mut stayed @ path shared, text shared, added owned
cut : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, unwrap shared
spelled : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, wrapped shared
tried : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
tried_on : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
