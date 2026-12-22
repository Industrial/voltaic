# voltaic 2 signature sidecar — generated, do not edit
absorb : Agreement -> &Agreement -> () ! mut it @ it unique, other shared
new : Agreement
parse_sig_args : &[String] -> Result<SigArgs, String> ! fail String + mut against + mut emit + mut index + mut json + mut require + mut verify + mut why + diverge @ args shared
sig_command : &[String] -> Result<(), String> ! fail String + io + mut against + mut blanks + mut contradictions + mut emit + mut index + mut json + mut missing + mut offending + mut require + mut it + mut sidecar + mut tally + mut told + mut verify + mut why + panic + diverge @ args shared
sidecar_path : &Path -> PathBuf @ input shared
built : &PathBuf -> Result<voltaic_lattice::Sidecar, String> ! fail String + io + mut sidecar @ input shared
built_from : &str -> &str -> Result<voltaic_lattice::Sidecar, String> ! fail String + mut sidecar @ shown shared, source shared
built_at : &Path -> &str -> &str -> Result<voltaic_lattice::Sidecar, String> ! fail String + mut sidecar @ at shared, shown shared, source shared
built_with : bool -> &Path -> &str -> &str -> Result<voltaic_lattice::Sidecar, String> ! fail String + mut sidecar @ accepting shared, at shared, shown shared, source shared
analysed : &voltaic_ast::Program -> &Path -> voltaic_lattice::Report @ program owned, at shared
write_sidecar : &PathBuf -> Result<(), String> ! fail String + io + mut sidecar @ input shared
sidecar_disagreement : &PathBuf -> &str -> Result<Option<voltaic_diag::Diagnostic>, String> ! fail String + io + mut sidecar @ input shared, source shared
publishes : &Path -> bool @ input shared
stale_sidecar : &Path -> &str -> String -> voltaic_diag::Diagnostic @ input shared, source shared, message owned
emit_one : &PathBuf -> Result<(), String> ! fail String + io + mut sidecar @ input shared
require_one : &PathBuf -> Result<usize, String> ! fail String + io @ input shared
deny_gate : &[PathBuf] -> &[String] -> Result<(), String> ! fail String + io + mut offending + mut told + diverge @ inputs shared, denied shared
gather : &PathBuf -> &mut Vec<PathBuf> -> () ! io + diverge @ input shared, found shared
deny_one : &PathBuf -> &[String] -> Result<usize, String> ! fail String + io + mut offending + mut told @ input shared, denied shared
why_diverges : &str -> &[voltaic_lattice::Witness] -> &str -> () ! io + mut told @ source shared, unfounded shared, name shared
semver : &PathBuf -> &PathBuf -> Result<(), String> ! fail String + io + mut sidecar @ input shared, older shared
self_free : &voltaic_lattice::Ty -> &voltaic_lattice::Inferred -> voltaic_lattice::Ty @ written owned, definition shared
verify_one : &PathBuf -> Result<Agreement, String> ! fail String + io + mut tally @ input shared
report : &PathBuf -> Option<&str> -> Result<(), String> ! fail String + io + mut blanks + panic @ input shared, why shared
listing : &[PathBuf] -> Result<(), String> ! fail String + io + mut contradictions + panic @ inputs shared
listed_one : &PathBuf -> Result<(Value, usize), String> ! fail String + io + panic @ input shared
member_value : &(String, String, String) -> Value @ member shared
judgement : &voltaic_lattice::Inferred -> &voltaic_lattice::Outcome -> &voltaic_lattice::Undecided -> Value @ definition shared, outcome shared, open shared
refinement : &voltaic_lattice::Checked -> Value @ checked shared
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
Agreement.absorb method
Agreement.new method
