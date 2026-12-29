# voltaic interface 1.0 — generated, do not edit
edition 4.0
absorb : Agreement -> &Agreement -> () ! mut it @ it unique, other shared
new : Agreement
parse_sig_args : &[String] -> Result<SigArgs, String> ! fail String + mut against + mut check + mut emit + mut index + mut json + mut require + mut verify + mut why + diverge @ args shared
sig_command : &[String] -> Result<(), String> ! fail String + io + mut against + mut blanks + mut check + mut contradictions + mut emit + mut index + mut json + mut missing + mut offending + mut require + mut it + mut sidecar + mut stale + mut tally + mut told + mut verify + mut why + panic + diverge @ args shared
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
semver : &PathBuf -> &PathBuf -> Result<(), String> ! fail String + io @ input shared, older shared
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
SigArgs.check field
SigArgs.require field
SigArgs.against field
SigArgs.json field
SigArgs.deny field
Agreement.checked field
Agreement.agreed field
Agreement.differed field
Agreement.absorb method
Agreement.new method
hash vh1:624bbe14587b5089bd8248002fccc60bc5192ae16c0fa27cc9b0946ba0f74b66 SigArgs
hash vh1:439ac46b9e38920a31d6b80e582dc8c41a01fbf9aa4183119415a44c80ab053f DENIABLE
hash vh1:5eb67c9bdb2ade0a55c39c3178305f25d52aa1dffe20881b6116985795fa4e94 Agreement
hash vh1:16a6d47659b7516b90356340ac31676400ded5e378ff3797c5e717a02fd8017b Agreement::absorb
hash vh1:b36f2d1921edfcdf063325379a998f8631e12523207ee3c4150a88328bb850d8 Agreement::new
hash vh1:b3ed489ee10048de83e68869f96083ad2ef9595265c6d53e8cee9023b2496015 parse_sig_args
hash vh1:3860714bd63b1f469d38cecfe28eb3038152f703d5e347a326e1cef38db5f633 sig_command
hash vh1:29ff71a4627fbaeaf001fb275071fae11eae96e35c48b1e1af9cb00bce539e7d sidecar_path
hash vh1:dbf03c9cc016a017ccf88602ec7fba696d7f2ebf4092eca226095af0ba453156 built
hash vh1:bea08a6b246f948c28dd3ea8c31a72c69176116afb3f0276f202a59b373d3f2b built_from
hash vh1:995114a0f97f6212f53a37dbb5bf1d34d756ee1ede43da93e662a879a127b0da analysed
hash vh1:a6633deb3f234573d5e4caa8d2d5946e760a68e88feb2448cb32bf9ebe09d188 write_sidecar
hash vh1:82b2df40bc5d85fecf6ed866e4cc43d5c795f5c5f4064ee7f1e8a54f32c00e08 sidecar_disagreement
hash vh1:ce4e6f623a051ff7169db8f32a8222a1659987fae449d563c352e0fb194aee0b publishes
