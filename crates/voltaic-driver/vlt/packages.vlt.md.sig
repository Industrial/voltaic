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
hash vh1:92f0f4359bcb1bea77799f8a97313ae8808893927dc1554dd5b0558673829e51 crate_vlt_dir
hash vh1:d98f6cdfcd7b4afd3a724b42ec7eba8f16e5c6e2e40eccc965d82268ddaae24d crate_interfaces
hash vh1:bb989d022a379b46d1ba502d75b213a2f5c92ddfe20ec4f4f6f11c7d20d4b518 package_dirs
hash vh1:6a7e9d1bef8388815db65c99fef5e62fcc31262b8c445b369a75b5ce2fe50794 refresh_packages
hash vh1:3ba51228044f47c1c1eff35ffd724479501be9306e07b2b2a988091a89751931 packages_cache
hash vh1:27b2c64dc5676a9bd40423ad32aafee2d3a6d66baf9ea29baaf53c539934a1ab manifests_of
hash vh1:480e98e2e30883bb7ad2f75f6b551ed020e132cfd971e793bb71fe80066c5e9f located
hash vh1:0fa33b5953fbe8b95d68c5082d929752a100e95aa7695f594e6b9b8fbb6ccbb0 package_field
