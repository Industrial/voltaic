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
hash vh1:276041f04273f2cddc4723854c6f91c5d869bfccb2983b35041537a892a876ea Checks::saved
hash vh1:3b213188e55c00af91912e410e20019ca5ba257bdafc28b316af537a9ac671cf Checks::changed
hash vh1:11fe4aa96bd503a6556270ecbd3c5af214a9a3ec913e30c6c13472aa3d10a349 Checks::start
hash vh1:ab25f4d65e38b06cc975aff401b5b21a0a92ec281939461e81ec0e0a4d76bb45 Checks::debounce
hash vh1:3655ecc46b7141f5e50baa551e579e4491607ac3bca306344be352c8bdc2cb63 source_of
hash vh1:c6e315054dbc395ff9ef7db20a8d995dc27719b516e8d7a18cdc33389994c400 published
hash vh1:e7932ad14c0283890f3682d24c432f3e70e972fbab2619f895967dd45c263eab checked
