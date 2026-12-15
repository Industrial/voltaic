# voltaic 2 signature sidecar — generated, do not edit
read : &serde_json::Value -> Settings ! none + io @ params shared
flag : &serde_json::Value -> &str -> Option<bool> ! none @ params shared, at shared
default_command : Vec<String> ! io
saved : Evaluations -> &Uri -> &str -> () ! io @ it shared, uri shared, source shared
commanded : Evaluations -> &Uri -> &str -> &str -> () @ it shared, uri shared, source shared, name shared
submit : Evaluations -> &Uri -> &str -> Vec<Candidate> -> () @ it shared, uri shared, source shared, wanted owned
outcomes : Evaluations -> &str -> &Uri -> Vec<(Candidate, Outcome)> @ it shared, source shared, uri shared
hints : Evaluations -> &str -> &Uri -> Range -> Vec<InlayHint> @ it shared, source owned, uri shared, within shared
lenses : Evaluations -> &str -> &Uri -> Vec<CodeLens> @ it shared, source shared, uri shared
annotated : Evaluations -> Option<Hover> -> &str -> &Uri -> Position -> Option<Hover> ! none @ it shared, found shared, source shared, uri shared, at shared
start : Outbox<Message> -> Settings -> Evaluations ! io @ outbox shared, settings shared
drop : Evaluations -> () ! io @ it shared
work : mpsc::Receiver<Job> -> Outbox<Message> -> Arc<Mutex<HashMap<u64, Outcome>>> -> Arc<AtomicU64> -> Settings -> PathBuf -> () ! io + mut expired + diverge @ queue shared, outbox shared, cache shared, current shared, settings shared, root shared
batch : &Job -> &Settings -> &Path -> &AtomicU64 -> Vec<(u64, Outcome)> ! io + mut expired + diverge @ job shared, settings shared, root shared, current shared
run : &Job -> &Settings -> &Path -> &Path -> &str -> Instant -> &AtomicU64 -> Ran ! io + diverge @ job shared, settings shared, root shared, loaded shared, name shared, deadline shared, current shared
concluded : bool -> &Path -> &Path -> Outcome ! io @ succeeded shared, out_path shared, err_path shared
COMMAND : &str
TIMEOUT_MS : u64
REFRESH : &str
NEXT : AtomicUsize
Settings.enabled field
Settings.timeout field
Settings.command field
Settings.refresh field
Settings.read method
Job.round field
Job.source field
Job.dir field
Job.wanted field
Ran.0 field
Evaluations.cache field
Evaluations.current field
Evaluations.jobs field
Evaluations.worker field
Evaluations.known field
Evaluations.root field
Evaluations.saved method
Evaluations.commanded method
Evaluations.submit method
Evaluations.outcomes method
Evaluations.hints method
Evaluations.lenses method
Evaluations.annotated method
Evaluations.start method
Evaluations.drop method
