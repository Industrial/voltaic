# voltaic interface 1.0 — generated, do not edit
edition 4.0
read : &serde_json::Value -> Settings ! io @ params shared
flag : &serde_json::Value -> &str -> Option<bool> ! none @ params shared, at shared
default_command : Vec<String> ! io
saved : Evaluations -> &Uri -> &str -> () ! io @ it unique, uri shared, source shared
commanded : Evaluations -> &Uri -> &str -> &str -> () @ it shared, uri shared, source shared, name shared
submit : Evaluations -> &Uri -> &str -> Vec<Candidate> -> () @ it shared, uri shared, source shared, wanted owned
outcomes : Evaluations -> &str -> &Uri -> Vec<(Candidate, Outcome)> @ it shared, source shared, uri shared
hints : Evaluations -> &str -> &Uri -> Range -> Vec<InlayHint> @ it shared, source owned, uri shared, within shared
lenses : Evaluations -> &str -> &Uri -> Vec<CodeLens> @ it shared, source shared, uri shared
annotated : Evaluations -> Option<Hover> -> &str -> &Uri -> Position -> Option<Hover> ! none @ it shared, found shared, source shared, uri shared, at shared
start : Outbox<Message> -> Settings -> Evaluations ! io @ outbox shared, settings shared
drop : Evaluations -> () ! io @ it unique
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
Ran.Finished variant 1
Ran.Expired variant 0
Ran.Cancelled variant 0
instance Drop Evaluations
hash vh1:4d0406d7cd7cbf30a0d484e3d520c01b1b51040531cb9f4d973b919508f9b293 COMMAND
hash vh1:69d3bea83a58f533f9fb7eeff3dfc64c9f78a9855159383ebc1b1e8d6769427a TIMEOUT_MS
hash vh1:191d99fef134e87f4a2b2bcb76a368d06d76d815276c246ca7264d9a7dcddd59 REFRESH
hash vh1:81fa6bb07816c0b7f768c68188615281e642d1034a844d04e84238f0b7234c84 Settings
hash vh1:31c09b45e76e34a9c88fe63f98169e4797438eb0db581c906af4df0afb02f365 Settings::read
hash vh1:5de4d273e87cd567dc150165d9019e828b233b485a329560b37efa69ff9a2153 Job
hash vh1:6bebf82a023e6a39ef84f08d468bf25d29b1fe1ca1749b82fc698f0f45652042 Ran
hash vh1:c292173e640cf2663652631c90c0e4a59c994bfdd61a8b8f7c3f6963e18a764c Evaluations
hash vh1:5c9fbb3735dd299af473cf0171bf3c5e55abbfd5a737b3de0fc39a3269394953 Evaluations::saved
hash vh1:c3a2f944109acc967398d8d390af78a6daee608b2906b87a52dac1646177444d Evaluations::commanded
hash vh1:5aa7ab9395c62e8b30f5379e675cd756f57d3f2fb8160be568fb1d49aee5bc25 Evaluations::hints
hash vh1:8e15af9cb7f208a15cc2f0835f7ce83454696f60848869f415b05b4e133e9d49 Evaluations::lenses
hash vh1:af156076864c3a0f0a2869ca25f312079cd09dd5f70b8e78b9c7d274ecca5bf7 Evaluations::annotated
hash vh1:d6f9d327a2f26eee4de10fe775e0e11594df582a496cb61e8d4ab8c369e744d5 Evaluations::start
hash vh1:e5fbbe9d7f2d138ad0c69d2ee827c60a25782e9d0e1b17612a9663297c81b532 NEXT
