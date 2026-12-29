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
hash vh1:c7c5ee92c37938494b182a73b07d7c4994c1a2d6c2767478747abbe247916f27 complete_interface
hash vh1:b91490518686adc0bd569ca7403a8c9ca97b57f7caad56cad8b369862f8db236 interface_hashes
hash vh1:f9a4d1c5d4c91b8adfb70de26a044b0e02d4f159484528a045d43f60f876ba31 exported_macros
hash vh1:8ab0f9f5f449e52c3a77d7b8e5a9120171eff0f2daa15a657eae596ba46bdae0 interface_paths
hash vh1:f24fb2d42ce655e9a11f56565ac3000e375b5eb8833bff35ce2b2a49c12f4fe0 interface_refusals
hash vh1:02d7505d2e81a8adb2557a2d3fdf3ae439cda8cecad049ff3df312660f7175e4 interface_warnings
