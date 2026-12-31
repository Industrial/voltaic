# voltaic interface 1.0 — generated, do not edit
edition 4.0
saved : Checks -> &Uri -> &str -> () @ it shared, uri shared, source shared
changed : Checks -> &Uri -> () @ it shared, uri shared
send : Checks -> &Uri -> Option<String> -> () @ it shared, uri shared, source owned
start : Outbox<Message> -> Duration -> Checks @ outbox shared, debounce shared
debounce : &serde_json::Value -> Duration @ params shared
drop : Checks -> () @ it unique
work : mpsc::Receiver<Job> -> Outbox<Message> -> Duration -> () ! io + mut waiting + diverge @ queue shared, outbox shared, debounce shared
verdict_of : &Running -> Result<voltaic_driver::CheckOutcome, String> -> Vec<Diagnostic> @ one shared, verdict shared
reused : &[voltaic_diag::Diagnostic] -> &str -> Vec<Diagnostic> @ lattice shared, source shared
source_of : &voltaic_diag::Diagnostic -> &str @ diagnostic shared
published : &Uri -> Vec<Diagnostic> -> Message @ uri shared, diagnostics owned
checked : &Notification -> &Documents -> &Checks -> &Connection -> () @ notification shared, documents shared, checks shared, connection shared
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
hash vh1:153d638953c6f61f783cc07d2a26ea49a82c4c19f0a5e0d05eaf3db7fedef04c DEBOUNCE_MS
hash vh1:065fa8cb6093482c2d59ce90c59f1fa84352abfa3a0229d25a5bc78021648e05 LATTICE
hash vh1:6c999c3eff8d8db94bdc84ee626104b202485a75e9580c212bdf6eb1b2c3492f RUSTC
hash vh1:95b08ff40e74c5cf766ff337c2af51e9c03ef5e1d3b0d65e02bbae267cd67208 VOLTAIC
hash vh1:84f1f3f860c55218860cd3f08b2068bb57e9c36f7945949c980e96b542bcf4dd Job
hash vh1:72bfc53dbece427abb1ebda2e91e523e04823ac4335c1219fae0f8d230c50561 Checks
hash vh1:ed6f9c16c72b5bcd70e2c4fc02431a9bf00ec785dd38f61ec086dcba34cc65f5 Checks::saved
hash vh1:294124b359df074fd29b1bfeed2f298eb1f1ac1feeaf786bb422441772d46eb2 Checks::changed
hash vh1:b7d3678d4ccefd1588c55a9bcb3b4ad3e9c48deead4e140aed1846d542490db5 Checks::start
hash vh1:a9b6a26a7af0a5728eaed2542184f17365d58545a27f2c358e52d2b4550ce51f Checks::debounce
hash vh1:d744d43dacab9574f5e3fe1595a465cf3c71f01f5579f4d1afe6f431fb3a831b source_of
hash vh1:712380e8b1a2970f75e998cd105a5868723000e4b9f4a2e3d0f071267ef51c81 published
hash vh1:5965da3af91734120bb475468b755c11b81f225b483cc99b94e687ad7e8bcd05 checked
