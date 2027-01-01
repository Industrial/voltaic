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
hash vh1:910fd9abcf7d2fc218a8395b2e6125c08a1b9a6793c29f670cf2708792f4d5b8 Checks::saved
hash vh1:1a9d96965b35628dab43a0d932b8dd7cf2b52402553913a1759d5b7c5abd2741 Checks::changed
hash vh1:135b22de3fb9d6aedb51110e4d260cd009ac12cc6fe28dcabff8369038a90184 Checks::start
hash vh1:a9b6a26a7af0a5728eaed2542184f17365d58545a27f2c358e52d2b4550ce51f Checks::debounce
hash vh1:d744d43dacab9574f5e3fe1595a465cf3c71f01f5579f4d1afe6f431fb3a831b source_of
hash vh1:712380e8b1a2970f75e998cd105a5868723000e4b9f4a2e3d0f071267ef51c81 published
hash vh1:156679eccfe978fec54a1a08baf65e98c60e69bf31e9fad9ed55dfbb7808aa73 checked
