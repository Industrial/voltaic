# voltaic interface 1.0 — generated, do not edit
edition 4.0
interface_text : &voltaic_lattice::Sidecar -> &Path -> String @ sidecar shared, input shared
complete_interface : &mut voltaic_lattice::Sidecar -> &Program -> &Path -> () ! io + mut index + mut sidecar + diverge @ sidecar unique, program shared, at shared
enumerated : &voltaic_ast::DataDecl -> bool @ d shared
arity_of : &ConstructorFields -> usize @ __vlt_a0 shared
published_hashes : &Path -> Vec<(String, String)> ! io @ at shared
exported_macros : &str -> Vec<String> ! mut index + diverge @ code shared
interface_paths : &Program -> &Path -> Vec<PathBuf> @ program shared, from shared
interface_refusals : &Program -> &Path -> Vec<crate::annotate::Unresolved> ! io @ program shared, from shared
interface_warnings : &Path -> &str -> Option<&Program> -> Vec<Diagnostic> ! io @ path shared, source shared, program shared
shown_path : &Path -> String ! io @ path shared
shown_kinds : &[String] -> String @ kinds shared
hash vh1:9e79e9c0b320372ea7836d811532708af4536eb7812df70f249eab36ed069403 interface_text
hash vh1:6e1a65a41ab1ba7f24b763b2f38dd0e1c436723829592af45b6604af202f4106 complete_interface
hash vh1:f9a4d1c5d4c91b8adfb70de26a044b0e02d4f159484528a045d43f60f876ba31 exported_macros
hash vh1:0df4c02e72a4cc9a292e6be786e1c3f56e2d2febcb087f2567bd50819338e195 interface_paths
hash vh1:aaad004a9b9fd419d8d05b88f6692997862526fc55b5cda2f8fd99e668c933d2 interface_refusals
hash vh1:683624799ee6305c5cfe7dfc40f61a2d0cff90ca09becb8b7b6de888275c6c52 interface_warnings
