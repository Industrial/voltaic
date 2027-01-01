# voltaic interface 1.0 — generated, do not edit
edition 4.0
git : &Path -> &[&str] -> Result<String, String> ! fail String + io @ dir shared, args shared
repository_root : &Path -> Result<PathBuf, String> ! fail String + io @ path shared
checkout_base : &Path -> &str -> &str -> &[String] -> Result<PathBuf, String> ! fail String + io @ root shared, purpose shared, revision owned, paths shared
sources_under : &Path -> Vec<PathBuf> ! io + diverge @ dir shared
collect_sources : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, found shared
hash vh1:94ccd05696013c8b9df1fb43205a5aa46e4a2cfe1b75c4dfd858b4698fba360e git
hash vh1:6fb690b0dc6b477d19349ceec4aef1c1cd7d885a8c9a78627bf99c20470f953e repository_root
hash vh1:9eed7ae688ca4d48a427641b6cb99331dd63d95921d7460e7e2e7c7bdd0cc824 checkout_base
hash vh1:3b0e9da076c5af33a87b059b7bbf0f57ff44d628adebf60836a533694e68281c sources_under
