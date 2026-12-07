# voltaic 2 signature sidecar — generated, do not edit
check : &Path -> &str -> Result<CheckOutcome, String> ! fail String + io @ path owned, source owned
new : &str -> Result<ScratchDir, String> ! fail String + io @ tag shared
path : ScratchDir -> &Path @ self shared
drop : ScratchDir -> () ! io @ self shared
diagnose : &Path -> &str -> &ParseFailure -> Vec<Diagnostic> @ path shared, source shared, failure shared
io_diagnostic : &str -> String -> Diagnostic @ path shared, message owned
rustc_path : Option<PathBuf> ! none + io
is_real_rustc : &Path -> bool ! io @ candidate shared
NEXT : std::sync::atomic::AtomicUsize
CheckOutcome.diagnostics field
CheckOutcome.failed field
ScratchDir.0 field
ScratchDir.new method
ScratchDir.path method
ScratchDir.drop method
