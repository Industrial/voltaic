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
hash vh1:1c6d6100efa296147e7caa81dc1288a6b31bbf64712856a5e2cdfea50894b6be Evaluations::saved
hash vh1:f7828c9fdb26f1d6f9583339733d140104f4f146f6243c57b73969c2a9f30578 Evaluations::commanded
hash vh1:96cec27a82d28762c3345f54f0dffefd76642d68aef4c9da1daeb742ca5c9925 Evaluations::hints
hash vh1:87cb6189c3a1889f3be14b8e7db63ebad914e0afca80dfe35abef71e4f858c0e Evaluations::lenses
hash vh1:7816a53abe4a54a47abda6c8e03338b65ab772fb4da400a0d7cf3d26f4328e95 Evaluations::annotated
hash vh1:bedfc97a9a3258b02da9c05ff24df4737eeae80d37526ee38c718ff72f581d0c Evaluations::start
