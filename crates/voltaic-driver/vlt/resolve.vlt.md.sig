# voltaic interface 1.0 — generated, do not edit
edition 4.0
crate_of : &str -> Option<String> ! none @ path owned
workspace_above : &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ from shared
sidecars_of : &Path -> &str -> Vec<PathBuf> ! io + diverge @ root shared, named shared
publishes_sidecars : &Path -> &str -> bool ! io + diverge @ root shared, named shared
gather : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, into shared
unpublished_fns : &Path -> Vec<(String, usize, u8)> ! io + mut climbed + mut here + diverge @ from owned
unpublished_fns_in : &Path -> &str -> Vec<(String, usize, u8)> ! io + mut climbed + mut here + diverge @ from shared, unit shared
module_stem : &Path -> String @ path shared
unpublished_members : &Path -> Vec<(String, u8)> ! io + mut climbed + mut here + diverge @ from shared
declared_elsewhere : &Program -> &Path -> &voltaic_lattice::Outcome -> &mut Declarations -> bool ! io + mut added + mut climbed + mut declared + mut here + diverge @ program shared, from shared, outcome shared, known shared
written_path : &voltaic_lattice::Ty -> &mut Vec<(String, String)> -> () @ side shared, into shared
declaring_dir : &str -> &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ path shared, from shared
declared_in : &Path -> &str -> Option<Vec<voltaic_lattice::Alias>> ! none + io + mut declared + diverge @ dir shared, name shared
gather_all : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, into shared
written_shape : &str -> u8 @ text shared
gather_sources : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, into shared
upstream_sidecars : &Path -> Vec<PathBuf> ! io + mut climbed + mut here + diverge @ from shared
upstream : &Program -> &Path -> Declarations ! io + mut climbed + mut found + mut here + mut paths + diverge @ program shared, from shared
defined_fns : &[Item] -> &mut Vec<String> -> () ! diverge @ items shared, into shared
shapes_by_name : &voltaic_lattice::Sidecar -> Vec<(String, u8)> ! mut found @ published shared
returned_shape : &str -> Option<u8> ! none @ judgement shared
shape_named : &[(String, u8)] -> &str -> Option<u8> ! none @ shapes shared, name shared
qualified_in : &Path -> Vec<(String, u8)> ! io + mut climbed + mut here + diverge @ from shared
qualify : &mut Vec<(String, u8)> -> &Path -> &str -> () ! io @ found shared, path shared, head shared
fallible_shape : &str -> Option<u8> ! none @ judgement shared
upstream_requirements : &Program -> &Path -> Vec<Requirement> ! io + mut climbed + mut here + diverge @ program shared, from shared
upstream_ensures : &Program -> &Path -> Vec<voltaic_lattice::Ensured> ! io + mut climbed + mut here + diverge @ program shared, from shared
imported_names : &Program -> Vec<String> @ program shared
head_of : &str -> &str -> &str -> Option<voltaic_ast::SignatureHead> ! none @ class_name shared, name shared, written shared
requirement_sidecars : &Program -> &Path -> Vec<PathBuf> ! io + mut climbed + mut here + diverge @ program shared, from shared
own_sidecar : &Path -> PathBuf @ from shared
home_sidecar : &Path -> &str -> Option<PathBuf> ! none + mut climbed + mut file + mut here + diverge @ from shared, named shared
vlt_above : &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ from shared
cargo_src : &Path -> bool @ dir shared
import_crate : &str -> Option<String> ! none @ path shared
reached_names : &Program -> &str -> Option<Vec<String>> ! none @ program shared, named shared
reaches : &Option<Vec<String>> -> &str -> bool @ __vlt_a0 shared, name shared
FOREIGN : &[&str]
hash vh1:a7609e3fdd494fdcfdb15d3c191fa614d194bb48dcd5d15284cacad9a29fffa9 FOREIGN
hash vh1:03e1294c2a9623ffb065b96a4f743176a222c5352d0235486f7bc3e9fba5c663 crate_of
hash vh1:699180fccfdd4620251b385b5b30a02fee1c1be6f98b3a5d3170ce3924f3e4ff workspace_above
hash vh1:f453bcc637b9f3584ebbcf4b1fc8fa776a33858ebe766f8a77d145efb8f62cff sidecars_of
hash vh1:5fbca08918ccd81a75e3ae09bf780bcc24408645aae9662fae83b0a59620e200 publishes_sidecars
hash vh1:09e1aa5c48ab3abf90c1cd9dbfc6126f4ee33bcc0bb714050599f34b8f0df493 gather
hash vh1:2f39fe934dee40c193e70b4e98ec2e52da48f912ba27152a70f5b37070f5ff1e unpublished_fns
hash vh1:612a2b717bfc212e1e91a56ccb1d17e9ce3e259ad51083b691b11bc827c1c200 unpublished_fns_in
hash vh1:d85e9313a82c7dba599ce7f8c215156591005356030e99dd71231a97a00cf109 module_stem
hash vh1:34cc04cf168cf25336ea9b9f62e93ffae349f9065e9953d3201ef75adba1188d unpublished_members
hash vh1:497b65a358a3225d6a773b06d03d9d1db9be5450e8c13b94099bd564fc3c11a9 declared_elsewhere
hash vh1:b3dd81c7e8a6ad6188718025bff3eba31c55b78dbcd2b743b63eb41bc9c734e3 declaring_dir
hash vh1:23f394fd91669acabcbf970b8c7481dfe3f8a9b8c8ece60df2062372fca04f51 upstream_sidecars
hash vh1:59d09906cb5221edff8e9b652551ebb84e909e9abddeae2bf48529896f0629ff upstream
hash vh1:dfdbfe6f54f1d18c2a554f8728badef331609c8cf27b5dfa3939f6e209a5f586 qualified_in
hash vh1:31d96d11552e3f64adf9f18408f62ac9d1b3cbf381f9c9018cb020175836bbfd upstream_requirements
hash vh1:cce24d08af1a7cf5ee63091e10744d5f6ff58065a1dc5aa9e13f16b2c2a1be0d upstream_ensures
hash vh1:dce55899a395bd5fd1fc37e771e54277c6b6323175b3dd7109433f378eb5e443 own_sidecar
hash vh1:de301930f831a8f61697a400e641ebacc119956be4135440e4a5953a7e512c78 home_sidecar
hash vh1:c683a31c177b88f9719843f47b1ec164995c0a7ea05d098eac15fe0e76419821 vlt_above
hash vh1:21dbb5696bc9fc118af33b3089209d7b620b519462c5cf1805444d543696e5f9 import_crate
