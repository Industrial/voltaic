# voltaic 2 signature sidecar — generated, do not edit
new : Agreement
absorb : &Agreement -> Agreement -> () ! mut self @ other shared, self unique
parse_sig_args : &[String] -> Result<SigArgs, String> ! fail String @ args shared
sig_command : &[String] -> Result<(), String> ! fail String + io @ args shared
sidecar_path : &Path -> PathBuf @ input shared
built : &PathBuf -> Result<voltaic_lattice::Sidecar, String> ! fail String @ input owned
built_from : &str -> &str -> Result<voltaic_lattice::Sidecar, String> ! fail String @ shown owned, source owned
built_at : &Path -> &str -> &str -> Result<voltaic_lattice::Sidecar, String> ! fail String @ at shared, shown shared, source shared
write_sidecar : &PathBuf -> Result<(), String> ! fail String + io @ input shared
sidecar_disagreement : &PathBuf -> &str -> Result<Option<voltaic_diag::Diagnostic>, String> ! fail String @ input owned, source owned
publishes : &Path -> bool @ input shared
stale_sidecar : &Path -> &str -> String -> voltaic_diag::Diagnostic @ input shared, source shared, message owned
emit_one : &PathBuf -> Result<(), String> ! fail String + io @ input shared
require_one : &PathBuf -> Result<usize, String> ! fail String @ input shared
deny_gate : &[PathBuf] -> &[String] -> Result<(), String> ! fail String + io @ inputs shared, denied shared
gather : &PathBuf -> &mut Vec<PathBuf> -> () @ input shared, found shared
deny_one : &PathBuf -> &[String] -> Result<usize, String> ! fail String @ input shared, denied shared
semver : &PathBuf -> &PathBuf -> Result<(), String> ! fail String + io @ input shared, older shared
self_free : &voltaic_lattice::Ty -> &voltaic_lattice::Inferred -> voltaic_lattice::Ty @ written owned, definition shared
verify_one : &PathBuf -> Result<Agreement, String> ! fail String @ input shared
report : &PathBuf -> Option<&str> -> Result<(), String> ! fail String + io @ input shared, why shared
listing : &[PathBuf] -> Result<(), String> ! fail String + io @ inputs shared
listed_one : &PathBuf -> Result<(Value, usize), String> ! fail String @ input shared
judgement : &voltaic_lattice::Inferred -> &voltaic_lattice::Outcome -> Value @ definition shared, outcome shared
parameter_mode : &str -> &voltaic_lattice::Mode -> Value @ parameter shared, mode shared
touching : &voltaic_lattice::Inferred -> &voltaic_lattice::Store -> Vec<usize> @ definition shared, store shared
DENIABLE : &[&str]
SigArgs.inputs field
SigArgs.why field
SigArgs.verify field
SigArgs.emit field
SigArgs.require field
SigArgs.against field
SigArgs.json field
SigArgs.deny field
Agreement.checked field
Agreement.agreed field
Agreement.differed field
Agreement.new method
Agreement.absorb method
