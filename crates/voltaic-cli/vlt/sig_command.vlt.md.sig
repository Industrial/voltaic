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
hash vh1:b366b47ac809c8c6f335127d2058f909355dfe72d5fa66c935c535dbbcb005b6 Agreement::absorb
hash vh1:13748a421d3847f05acbb4616e2c2a249b4f180398a69f7c27082692228a1a9b Agreement::new
hash vh1:2a051a66a82104b55058f925134de355da2a8d9cdff932a8bf6bc1d453497198 parse_sig_args
hash vh1:2290ea0dd8e9e8b2af22ac5ea91ba62b33b81bf5695355d7cdd1d561628e11cc sig_command
hash vh1:379c215d7c9d3a52bf6254ffc710229a3636be05e454d94b67c6c0a1456507a4 sidecar_path
hash vh1:d9497582becc31efa2b3c5c610649ad9d5544489c0e62b99c048eb7caa7c9a11 built
hash vh1:e9225e9736505491bcd9d2604b49198058245e4f086ac1f382135139a449d2ec built_from
hash vh1:ab16793a3578d754d2577894c88312f00a522f06f0504f7e65c01ad4a2d9c968 analysed
hash vh1:6b619166e5c9f88824c02b89b20bc76826ee930d6d7eb3fe7b1841221fde556f write_sidecar
hash vh1:dc0e71f2bc6e55378fe0d4227ab92011cf77073477da5b777069a91077707814 sidecar_disagreement
hash vh1:ce4e6f623a051ff7169db8f32a8222a1659987fae449d563c352e0fb194aee0b publishes
