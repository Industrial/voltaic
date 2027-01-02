# voltaic interface 1.0 — generated, do not edit
edition 4.0
members_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut at + mut changed + mut current + mut each + mut header + mut inside + mut lead + mut moved + mut nth + mut pad + mut run + diverge @ files shared, dry_run shared
members_one : &PathBuf -> &str -> bool -> Result<(usize, Vec<String>), String> ! fail String + mut at + mut current + mut each + mut header + mut inside + mut lead + mut nth + mut pad + diverge @ path shared, source shared, dry_run shared
gated : &std::path::Path -> &str -> &voltaic_driver::Moved -> Result<String, String> ! fail String + mut current + mut header + mut inside + mut lead + mut pad @ path shared, source shared, found shared
members_compared : &std::path::Path -> &str -> &str -> Result<Option<String>, String> ! fail String + mut current + mut header + mut inside + mut lead + mut pad @ path shared, original shared, migrated shared
impl_set : &str -> (Vec<String>, Vec<String>) ! mut current + mut header + mut inside + mut lead + mut pad @ text shared
hash vh1:441d2d7237f1070b90dc52734bd1da22c5818caf21281d3daabda549a96e5160 members_command
hash vh1:afb05a0b46dff3f166e85a82dfe225383fcaffc270ab15183eb44c90993fff05 members_compared
