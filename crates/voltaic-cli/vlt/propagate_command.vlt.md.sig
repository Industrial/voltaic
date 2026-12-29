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
hash vh1:e6d71a44a2a0b975ff3b20d7312e7bdaedb47142cfea3ec6ef3846c7f4adbab0 propagate_command
hash vh1:77e943def9b56b9f9b59a770d02a72f1cf4815dd382638bf07b24839e847e083 reified
