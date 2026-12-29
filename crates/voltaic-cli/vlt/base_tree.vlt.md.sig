# voltaic 2 signature sidecar — generated, do not edit
git : &Path -> &[&str] -> Result<String, String> ! fail String + io @ dir shared, args shared
repository_root : &Path -> Result<PathBuf, String> ! fail String + io @ path shared
checkout_base : &Path -> &str -> &str -> &[String] -> Result<PathBuf, String> ! fail String + io @ root shared, purpose shared, revision owned, paths shared
sources_under : &Path -> Vec<PathBuf> ! io + diverge @ dir shared
collect_sources : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, found shared
