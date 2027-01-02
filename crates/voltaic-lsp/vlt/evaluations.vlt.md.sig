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
work : mpsc::Receiver<Job> -> Outbox<Message> -> Arc<Mutex<HashMap<u64, Outcome>>> -> Arc<AtomicU64> -> Settings -> PathBuf -> () ! io + mut cancelled + mut expired + diverge @ queue shared, outbox shared, cache shared, current shared, settings shared, root shared
batch : &Job -> &Settings -> &Path -> &AtomicU64 -> Vec<(u64, Outcome)> ! io + mut cancelled + mut expired + diverge @ job shared, settings shared, root shared, current shared
run : &Job -> &Settings -> &Path -> &Path -> &str -> Instant -> &AtomicU64 -> Ran ! io + diverge @ job shared, settings shared, root shared, loaded shared, name shared, deadline shared, current shared
polled : &mut Child -> &Job -> Instant -> &AtomicU64 -> &Path -> &Path -> Option<Ran> ! none + io @ child shared, job shared, deadline shared, current shared, out_path owned, err_path owned
concluded : bool -> &Path -> &Path -> Outcome ! io @ succeeded shared, out_path shared, err_path shared
COMMAND : &str
TIMEOUT_MS : u64
REFRESH : &str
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
hash vh1:a97449a065d2ced18a034c02d89cb730ab1b24ef3dd896bcaf46dde5718394e9 COMMAND
hash vh1:b735fabbca4ad19a465ab34b7fa786e59a5cc4f8792368f381831820f61a4e60 TIMEOUT_MS
hash vh1:c2f5602a0e771bc9958b4c7fa87e1b4e253037b4f80df352a08f7fbf066befb3 REFRESH
hash vh1:81fa6bb07816c0b7f768c68188615281e642d1034a844d04e84238f0b7234c84 Settings
hash vh1:ef4000b85de86707d25dc1c81c25261ae63555d4302fcd653b8672a3ddf9aad6 Settings::read
hash vh1:5de4d273e87cd567dc150165d9019e828b233b485a329560b37efa69ff9a2153 Job
hash vh1:6bebf82a023e6a39ef84f08d468bf25d29b1fe1ca1749b82fc698f0f45652042 Ran
hash vh1:c292173e640cf2663652631c90c0e4a59c994bfdd61a8b8f7c3f6963e18a764c Evaluations
hash vh1:ea5e64cdc4f0601ec2416fb9c7d0e9f3fcca9a455ed8ee8723718da70eae6529 Evaluations::saved
hash vh1:87651c8d831b5c6f179281fe7689115a4c06eb7d8e4254e46891e22ef6668884 Evaluations::commanded
hash vh1:4c6a39133ae794b1219d7f284f9d3e0a1e480f0e23e23c84a2d49f7f4b6743f8 Evaluations::hints
hash vh1:2aa18801ca72aabfa3311dbf4c2fb6612b9d503d23c4d510421334eadb132fb2 Evaluations::lenses
hash vh1:87e7aba6d0370af30695a63c6cdca1d31d87d5ef6217a8eddff33e91844add77 Evaluations::annotated
hash vh1:43f17373060ca40d331fcde08cb94bd61b90b9d6c938be41225831679fffe47a Evaluations::start
