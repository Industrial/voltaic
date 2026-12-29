# voltaic interface 1.0 — generated, do not edit
edition 4.0
members_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut at + mut changed + mut current + mut each + mut header + mut inside + mut lead + mut moved + mut nth + mut pad + mut run + diverge @ files shared, dry_run shared
members_one : &PathBuf -> &str -> bool -> Result<(usize, Vec<String>), String> ! fail String + mut at + mut current + mut each + mut header + mut inside + mut lead + mut nth + mut pad + diverge @ path shared, source shared, dry_run shared
gated : &std::path::Path -> &str -> &voltaic_driver::Moved -> Result<String, String> ! fail String + mut current + mut header + mut inside + mut lead + mut pad @ path shared, source shared, found shared
members_compared : &std::path::Path -> &str -> &str -> Result<Option<String>, String> ! fail String + mut current + mut header + mut inside + mut lead + mut pad @ path shared, original shared, migrated shared
impl_set : &str -> (Vec<String>, Vec<String>) ! mut current + mut header + mut inside + mut lead + mut pad @ text shared
hash vh1:63745fb807394393c0470693524e5d8282c0e800dafbb890e5167b2384e8682f members_command
hash vh1:78acc6459c82b808b9f54894df66997f57641dcf5b89fe1f52a2866720c1346b members_compared
