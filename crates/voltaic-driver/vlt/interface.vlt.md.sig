# voltaic interface 1.0 — generated, do not edit
edition 4.0
interface_text : &voltaic_lattice::Sidecar -> &Path -> String @ sidecar shared, input shared
complete_interface : &mut voltaic_lattice::Sidecar -> &Program -> &Path -> () ! io + mut index + mut sidecar + diverge @ sidecar unique, program shared, at shared
enumerated : &voltaic_ast::DataDecl -> bool @ d shared
arity_of : &ConstructorFields -> usize @ __vlt_a0 shared
interface_hashes : &Path -> Vec<(String, String)> ! io @ at shared
exported_macros : &str -> Vec<String> ! mut index + diverge @ code shared
interface_paths : &Program -> &Path -> Vec<PathBuf> @ program shared, from shared
interface_refusals : &Program -> &Path -> Vec<crate::annotate::Unresolved> ! io @ program shared, from shared
interface_warnings : &Path -> &str -> Option<&Program> -> Vec<Diagnostic> ! io @ path shared, source shared, program shared
shown_path : &Path -> String ! io @ path shared
shown_kinds : &[String] -> String @ kinds shared
hash vh1:9e79e9c0b320372ea7836d811532708af4536eb7812df70f249eab36ed069403 interface_text
hash vh1:1b452916e8a880ca22dcb4cdb5e9d49092adb9a4bdb852ccd00ce5afa5f2f77e complete_interface
hash vh1:e06a4fe0e9c232a5bfa049e383c85992ba1dfa2b9ef7bc7de7b1a9f5a0738237 interface_hashes
hash vh1:f9a4d1c5d4c91b8adfb70de26a044b0e02d4f159484528a045d43f60f876ba31 exported_macros
hash vh1:8ab0f9f5f449e52c3a77d7b8e5a9120171eff0f2daa15a657eae596ba46bdae0 interface_paths
hash vh1:381c05fd9885c5b2d82245417859413a28b1c274dc1ecacfe7cbb7d85f8ad026 interface_refusals
hash vh1:dd5508d01ef06e09b266b4db14d1c530c94d9599bb95dfd43aea6d35b885e158 interface_warnings
