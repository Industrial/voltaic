# voltaic interface 1.0 — generated, do not edit
edition 4.0
members_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut at + mut changed + mut current + mut each + mut header + mut inside + mut lead + mut moved + mut nth + mut pad + mut run + diverge @ files shared, dry_run shared
members_one : &PathBuf -> &str -> bool -> Result<(usize, Vec<String>), String> ! fail String + mut at + mut current + mut each + mut header + mut inside + mut lead + mut nth + mut pad + diverge @ path shared, source shared, dry_run shared
gated : &std::path::Path -> &str -> &voltaic_driver::Moved -> Result<String, String> ! fail String + mut current + mut header + mut inside + mut lead + mut pad @ path shared, source shared, found shared
members_compared : &std::path::Path -> &str -> &str -> Result<Option<String>, String> ! fail String + mut current + mut header + mut inside + mut lead + mut pad @ path shared, original shared, migrated shared
impl_set : &str -> (Vec<String>, Vec<String>) ! mut current + mut header + mut inside + mut lead + mut pad @ text shared
hash vh1:306c7d54155f9e14a3f24a9fb41b53d3e3215e6b9b6ae3469356bf48791c61af members_command
hash vh1:3b3bd7913458e0edb119efee5cb5a9c168360eb6af882ccf27d382b4410aa0b9 members_compared
