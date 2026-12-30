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
hash vh1:b2b154cfcb8356a77d7964adc8b7fb00e20987c790a24fbec78a726dcef382d3 crate_of
hash vh1:1b577a35823e6b7275b859f15b8c944ae479a58bed932a2569fce4ecb74aa51d workspace_above
hash vh1:81d38b01885188b53d8e0b70d7fc7ac144a7f7657bf3cb02a92bc7d0299e1e25 sidecars_of
hash vh1:eff56d07cb8f4f225f8b626d005acff4afc0f198c79139663ebf57f7567e5bb8 publishes_sidecars
hash vh1:bf20980ae538be3d93d60b80ebed00fb68b5cd4f19d6e0a55b2ffaf5fec77a2e gather
hash vh1:9dc7a6378d22cf5be5d49f409f4924f914d265bf3b13067adfca1e3e0c729b27 unpublished_fns
hash vh1:bbd5ac9b6f543b88ac84ba0f7fb4f2a251698cd60db473f796d2956f9e8f6389 unpublished_fns_in
hash vh1:d85e9313a82c7dba599ce7f8c215156591005356030e99dd71231a97a00cf109 module_stem
hash vh1:d84a194929e53243f6d836deeda0a1adf0d39ebd67179602d45b1ba0fcb21c67 unpublished_members
hash vh1:28074df15348d669302894e959f009a702d1d8a133cf219b822c72380eb853dc declared_elsewhere
hash vh1:92bdd947ccd05bf527cde68da59072c8ca988478e77f1846eec295393c9bd79e upstream_sidecars
hash vh1:1710411eeb042a4b2f30b60d29f7433b8b543d62477a71b92de9e88d4bdcde33 upstream
hash vh1:b6339c66b9a63411bb7402dbbe8b09b6313460b5c6f29fbc6afa701a04f324b0 qualified_in
hash vh1:8eae8a6efdbcda40d4850640622b83707b262c0858cbaacea7ee08deaacdfd88 upstream_requirements
hash vh1:c9d2eebf11dcedced98539b260f1eec17b8db313440e10b5892cf25be02760b6 upstream_ensures
hash vh1:dce55899a395bd5fd1fc37e771e54277c6b6323175b3dd7109433f378eb5e443 own_sidecar
hash vh1:8ad25d16c577d4144d21c26de68314ccd94fda9da73c772e12ce08074f4dcdd1 home_sidecar
hash vh1:41f5c728bbcaac622ba4852f93d7bcc05a4589e2f58b5c023a26161d4a088635 vlt_above
hash vh1:00a34cecbde6031f2c6d6404c2968e2382b208d0adbb2f297516eb2d7a3a1c52 import_crate
