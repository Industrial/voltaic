# voltaic interface 1.0 — generated, do not edit
edition 4.0
saved : Checks -> &Uri -> &str -> () ! diverge @ it shared, uri shared, source shared
changed : Checks -> &Uri -> () ! diverge @ it shared, uri shared
send : Checks -> &Uri -> Option<String> -> () ! diverge @ it shared, uri shared, source owned
start : Outbox<Message> -> Duration -> Checks @ outbox shared, debounce shared
debounce : &serde_json::Value -> Duration @ params shared
drop : Checks -> () @ it unique
work : mpsc::Receiver<Job> -> Outbox<Message> -> Duration -> () ! io + mut waiting + diverge @ queue shared, outbox shared, debounce shared
verdict_of : &Running -> Result<voltaic_driver::CheckOutcome, String> -> Vec<Diagnostic> @ one shared, verdict shared
reused : &[voltaic_diag::Diagnostic] -> &str -> Vec<Diagnostic> @ lattice shared, source shared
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
instance Drop Checks
hash vh1:e338d135d5c06b39125e6633bb0d80bd72fd7c3ae67bc7f3c6df7311c8b7bbca DEBOUNCE_MS
hash vh1:ad09cf524269395db49006d43600f0372c6daa4866caefffbbb102c364719d20 LATTICE
hash vh1:dbcf16c1423e2a72ecbdb3e6ce9a71255244faa6bde83e98411de2e8d0f96343 RUSTC
hash vh1:2cbc0cf5aa6f19acca358bada267c5809a2abc9fd1d7baa5e9c87089eea42e57 VOLTAIC
hash vh1:84f1f3f860c55218860cd3f08b2068bb57e9c36f7945949c980e96b542bcf4dd Job
hash vh1:72bfc53dbece427abb1ebda2e91e523e04823ac4335c1219fae0f8d230c50561 Checks
hash vh1:ed6f9c16c72b5bcd70e2c4fc02431a9bf00ec785dd38f61ec086dcba34cc65f5 Checks::saved
hash vh1:294124b359df074fd29b1bfeed2f298eb1f1ac1feeaf786bb422441772d46eb2 Checks::changed
hash vh1:4102b5d3e3f6ce945c11708ff1de8e4eacaa2d1c37698059c3ad5b65cf9f264b Checks::start
hash vh1:7dc962b86590bdbedb5dc26cd9c0622848b51a905649c15a14ead4f56a50c506 Checks::debounce
hash vh1:24049f3dc576d2b7dfc941e42e47d8392ce1436cfa1d2ad4ac9c0e8e44c48e93 source_of
hash vh1:712380e8b1a2970f75e998cd105a5868723000e4b9f4a2e3d0f071267ef51c81 published
hash vh1:efa44b4b0bf1283a900d6bffbf22aa81271fd2e0c41acd3224eff90089df673f checked
