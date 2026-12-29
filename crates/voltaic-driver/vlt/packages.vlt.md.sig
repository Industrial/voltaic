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
hash vh1:e5ad524a6ecaa8f3bcd1b78a22d36a111947297d073f2668d5821897f4fc0328 crate_vlt_dir
hash vh1:15bff89eb5668f2b8675d0b48d7e2bdc5a44077981ede56d539e1952a0f8cc08 crate_interfaces
hash vh1:4fdbda575f78319f5cce68cabb9529aaf4f9e1f396ee88bed27455c021122d1a package_dirs
hash vh1:c0277f641b1b0fe67c9cda138be9306a1a91e8617279dcf88caf95bf3e606365 refresh_packages
hash vh1:3ba51228044f47c1c1eff35ffd724479501be9306e07b2b2a988091a89751931 packages_cache
hash vh1:42b80a469e6e40f0627beee812bf10ac60fb87a92ee1c948e7d123c438b1748d manifests_of
hash vh1:5f2fa8e8191ba25cf2181a49a8413e407c92ddd875747b66e65cc846cfceea8a located
hash vh1:0fff6f6576ef8b18cd3c0052dac61eadcb051a3d1c9e6dd5fa0e6a808a120789 package_field
