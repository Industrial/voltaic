# voltaic interface 1.0 — generated, do not edit
edition 4.0
root : PathBuf
main : Result<(), String> ! fail String + io + mut total_bytes + mut total_time
sources : &Path -> Result<Vec<(String, String)>, String> ! fail String + io @ dir shared
machine : String ! io
model_name : &str -> Option<String> ! none @ body shared
render : &[(String, usize, Duration)] -> usize -> Duration -> &str -> &Refinements -> String @ rows shared, total_bytes shared, total_time shared, machine_text shared, refined shared
refinement_section : &Refinements -> String @ refined shared
