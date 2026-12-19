# voltaic 2 signature sidecar — generated, do not edit
check : &Path -> &str -> Result<CheckOutcome, String> ! fail String + io @ path shared, source shared
provisional : &Path -> &str -> Provisional ! io @ path owned, source owned
is_provisional : &Diagnostic -> bool @ diagnostic shared
confirmed : &[Diagnostic] -> &CheckOutcome -> Vec<Diagnostic> ! fail String + io @ lattice shared, verdict shared
standing : &[Diagnostic] -> &CheckOutcome -> Vec<Diagnostic> @ lattice shared, verdict shared
is_final : Provisional -> bool @ it shared
poll : RustcPass -> Option<Result<CheckOutcome, String>> ! fail String + none + io @ it shared
wait : RustcPass -> Result<CheckOutcome, String> ! fail String + io @ it shared
cancel : RustcPass -> () ! io @ it shared
verdict : RustcPass -> bool -> Result<CheckOutcome, String> ! fail String + io @ it shared, succeeded shared
start : Provisional -> Result<RustcPass, String> ! fail String + io @ pass shared
path : ScratchDir -> &Path @ it shared
new : &str -> Result<ScratchDir, String> ! fail String + io @ tag shared
drop : ScratchDir -> () ! io @ it shared
diagnose : &Path -> &str -> &ParseFailure -> Vec<Diagnostic> @ path shared, source shared, failure shared
io_diagnostic : &str -> String -> Diagnostic @ path shared, message owned
rustc_path : Option<PathBuf> ! none + io
is_real_rustc : &Path -> bool ! io @ candidate shared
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
RustcPass.poll method
RustcPass.wait method
RustcPass.cancel method
RustcPass.verdict method
RustcPass.start method
CheckOutcome.diagnostics field
CheckOutcome.failed field
ScratchDir.0 field
ScratchDir.path method
ScratchDir.new method
ScratchDir.drop method
