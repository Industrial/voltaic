# voltaic 2 signature sidecar — generated, do not edit
check : &Path -> &str -> Result<CheckOutcome, String> ! fail String + io + mut failed @ path shared, source shared
provisional : &Path -> &str -> Provisional ! io @ path owned, source owned
is_provisional : &Diagnostic -> bool @ diagnostic shared
confirmed : &[Diagnostic] -> &CheckOutcome -> Vec<Diagnostic> ! io + mut failed @ lattice shared, verdict shared
standing : &[Diagnostic] -> &CheckOutcome -> Vec<Diagnostic> @ lattice shared, verdict shared
is_final : Provisional -> bool @ it shared
is_cargo : RustcPass -> bool @ it shared
label : RustcPass -> &str @ it shared
poll : RustcPass -> Option<Result<CheckOutcome, String>> ! none + io + mut failed @ it shared
wait : RustcPass -> Result<CheckOutcome, String> ! fail String + io + mut failed @ it shared
cancel : RustcPass -> () ! io + mut failed @ it shared
verdict : RustcPass -> bool -> Result<CheckOutcome, String> ! fail String + io + mut failed @ it shared, succeeded shared
start : Provisional -> Result<RustcPass, String> ! fail String @ pass shared
start_warm : Provisional -> Result<RustcPass, String> ! fail String + io @ pass shared
start_rustc : Ready -> Result<RustcPass, String> ! fail String + io @ ready owned
start_cargo : Ready -> PathBuf -> Result<RustcPass, String> ! fail String + io @ ready owned, root owned
cargo_project : &Path -> Option<PathBuf> ! none + io @ source shared
cargo_path : PathBuf ! io
cargo_verdict : &Ready -> &Path -> &[RustcMessage] -> &str -> bool -> Result<CheckOutcome, String> ! fail String + io + mut failed @ ready shared, root shared, messages shared, stderr shared, succeeded shared
path : ScratchDir -> &Path @ it shared
new : &str -> Result<ScratchDir, String> ! fail String + io @ tag shared
drop : ScratchDir -> () ! io @ it shared
diagnose : &Path -> &str -> &ParseFailure -> Vec<Diagnostic> @ path shared, source shared, failure shared
io_diagnostic : &str -> String -> Diagnostic @ path shared, message owned
rustc_path : Option<PathBuf> ! none + io
is_real_rustc : &Path -> bool ! io @ candidate shared
CARGO_CHECK_VARIABLE : &str
NEXT : std::sync::atomic::AtomicUsize
Provisional.diagnostics field
Provisional.failed field
Provisional.ready field
Provisional.is_final method
Ready.program field
Ready.r#rust field
Ready.map field
Ready.path field
Ready.source field
RustcPass.child field
RustcPass.dir field
RustcPass.vrs field
RustcPass.ready field
RustcPass.project field
RustcPass.is_cargo method
RustcPass.label method
RustcPass.poll method
RustcPass.wait method
RustcPass.cancel method
RustcPass.verdict method
RustcPass.start method
RustcPass.start_warm method
RustcPass.start_rustc method
RustcPass.start_cargo method
CheckOutcome.diagnostics field
CheckOutcome.failed field
ScratchDir.0 field
ScratchDir.path method
ScratchDir.new method
ScratchDir.drop method
