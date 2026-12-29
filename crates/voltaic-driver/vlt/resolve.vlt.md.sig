# voltaic 2 signature sidecar — generated, do not edit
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
vlt_above : &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ from shared
cargo_src : &Path -> bool @ dir shared
import_crate : &str -> Option<String> ! none @ path shared
reached_names : &Program -> &str -> Option<Vec<String>> ! none @ program shared, named shared
reaches : &Option<Vec<String>> -> &str -> bool @ __vlt_a0 shared, name shared
FOREIGN : &[&str]
