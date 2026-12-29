# voltaic interface 1.0 — generated, do not edit
edition 4.0
crate_vlt_dir : &Path -> &str -> Option<PathBuf> ! none + io + mut escaped + mut inside + mut rest + diverge @ from shared, named shared
crate_interfaces : &Path -> &str -> Vec<PathBuf> ! io + mut escaped + mut inside + mut rest + diverge @ from shared, named shared
package_dirs : &Path -> Vec<(String, String, PathBuf)> ! io + mut escaped + mut inside + mut rest + diverge @ from shared
refresh_packages : &Path -> &Path -> Vec<(String, String, PathBuf)> ! io + mut escaped + mut inside + mut rest + diverge @ root shared, cache shared
packages_cache : &Path -> &[u8] -> PathBuf @ root shared, lock shared
cargo_metadata : &Path -> String ! io @ root shared
manifests_of : &str -> Vec<PathBuf> ! mut escaped + mut rest + diverge @ json shared
json_string : &str -> (String, usize) ! mut escaped @ text shared
located : Vec<PathBuf> -> Vec<(String, String, PathBuf)> ! io + mut inside @ manifests shared
unique : Vec<(String, String, PathBuf)> -> Vec<(String, String, PathBuf)> @ rows shared
package_field : &str -> &str -> String ! mut inside @ manifest shared, key shared
render_packages : &[(String, String, PathBuf)] -> String @ rows shared
read_packages : &str -> Vec<(String, String, PathBuf)> @ text shared
PACKAGES_FORMAT : &str
hash vh1:111b99805a28f9f201fb1ef7c524d8406302f535e134fc124d0849f3d8a72071 PACKAGES_FORMAT
hash vh1:44a8c45c638e24473596279e77abd49fe337369d4902cfc40f8cd4005810dfb4 crate_vlt_dir
hash vh1:73d7da157a88c4be92551d2f2cc55df1eda5075fc9cff0078920720728e17db8 crate_interfaces
hash vh1:2057d9da680004dc11300826fffc2ab29ea39b0d3fd678051bb7fdfc6f28e019 package_dirs
hash vh1:b34d85df7e5d0cb6cac614a484214da32ef3bc6560c84521aac80b0426401613 refresh_packages
hash vh1:3ba51228044f47c1c1eff35ffd724479501be9306e07b2b2a988091a89751931 packages_cache
hash vh1:42b80a469e6e40f0627beee812bf10ac60fb87a92ee1c948e7d123c438b1748d manifests_of
hash vh1:5f2fa8e8191ba25cf2181a49a8413e407c92ddd875747b66e65cc846cfceea8a located
hash vh1:0fff6f6576ef8b18cd3c0052dac61eadcb051a3d1c9e6dd5fa0e6a808a120789 package_field
