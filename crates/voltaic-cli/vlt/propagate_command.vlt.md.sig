# voltaic interface 1.0 — generated, do not edit
edition 4.0
propagate_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut added + mut all + mut dropped + mut kept + mut now + mut sites + mut stayed + mut text @ files shared, dry_run shared
reified : &Path -> &str -> (String, usize, usize, usize, usize) ! mut added + mut all + mut dropped + mut now + mut sites + mut stayed + mut text @ path shared, source shared
chained : &str -> bool @ text shared
marking : &Path -> &str -> Vec<(usize, usize)> -> bool -> (String, usize) ! mut added + mut all + mut sites + mut text @ path shared, source shared, found shared, armed shared
dropping : &Path -> &str -> usize -> (String, usize, usize, usize, usize) ! mut all + mut dropped + mut now + mut stayed @ path shared, text shared, added owned
cut : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, unwrap shared
spelled : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, wrapped shared
tried : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
tried_on : &Path -> &str -> &str -> Option<String> ! none @ path shared, before shared, trial shared
hash vh1:13845bf0562c67569936a2a7020b93263ac55768672f082af52c7008fef97eb0 propagate_command
hash vh1:f1bd093c992fc6231439dff1af1a9a5f48853daf18969f1c10abb042bb2f8e61 reified
