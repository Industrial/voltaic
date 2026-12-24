# voltaic 2 signature sidecar — generated, do not edit
saved : Checks -> &Uri -> &str -> () ! diverge @ it shared, uri shared, source shared
changed : Checks -> &Uri -> () ! diverge @ it shared, uri shared
send : Checks -> &Uri -> Option<String> -> () ! diverge @ it shared, uri shared, source owned
start : Outbox<Message> -> Duration -> Checks @ outbox shared, debounce shared
debounce : &serde_json::Value -> Duration @ params shared
drop : Checks -> () @ it unique
work : mpsc::Receiver<Job> -> Outbox<Message> -> Duration -> () ! io + mut waiting + diverge @ queue shared, outbox shared, debounce shared
verdict_of : &Running -> Result<voltaic_driver::CheckOutcome, String> -> Vec<Diagnostic> @ one shared, verdict shared
source_of : &voltaic_diag::Diagnostic -> &str @ diagnostic shared
published : &Uri -> Vec<Diagnostic> -> Message @ uri shared, diagnostics owned
checked : &Notification -> &Documents -> &Checks -> &Connection -> () ! diverge @ notification shared, documents shared, checks shared, connection shared
DEBOUNCE_MS : u64
LATTICE : &str
RUSTC : &str
VOLTAIC : &str
Job.uri field
Job.source field
Waiting.uri field
Waiting.source field
Waiting.due field
Running.uri field
Running.source field
Running.lattice field
Running.pass field
Checks.jobs field
Checks.worker field
Checks.saved method
Checks.changed method
Checks.send method
Checks.start method
Checks.debounce method
Checks.drop method
