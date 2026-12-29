# voltaic interface 1.0 — generated, do not edit
edition 4.0
migrate_text : &Path -> &str -> &[Rewrite] -> (fn(&Path, &str) -> Result<String, String> ! e) -> Outcome ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + mut text + diverge + e @ path shared, page shared, rewrites shared, sidecar shared
migrate_after : &Path -> &str -> &[Rewrite] -> (fn(&Path, &str) -> Result<String, String> ! e) -> &[(String, bool)] -> Outcome ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + mut text + diverge + e @ path shared, page shared, rewrites shared, sidecar shared, history shared
reading_for : &str -> &[(String, bool)] -> Option<voltaic_lattice::PropagationReading> ! none @ name shared, ran shared
rank : &str -> Option<usize> ! none @ name shared
out_of_order : &str -> &[(String, bool)] -> Option<Refusal> ! none @ name shared, ran shared
ledger_path : &Path -> PathBuf @ path shared
ledger_of : &Path -> Vec<(String, bool)> ! io @ path shared
ledger_line : &str -> Option<(String, bool)> ! none @ line shared
write_ledger : &Path -> &[(String, bool)] -> Result<(), String> ! fail String + io @ path shared, ran shared
step : &Path -> &Rewrite -> &str -> (fn(&Path, &str) -> Result<String, String> ! e) -> Result<(String, Vec<Refusal>), Refusal> ! fail Refusal + mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + diverge + e @ path shared, rewrite shared, page shared, sidecar shared
relined : &str -> &str -> Vec<Refusal> -> Vec<Refusal> ! mut a + mut b + mut head + mut i + mut j + mut open + mut table + mut tail + diverge @ was shared, now shared, sites shared
moved_line : &[Hunk] -> usize -> usize ! mut grown + mut shrunk @ changes shared, line shared
gated : &Path -> &Rewrite -> &str -> &str -> &Rewritten -> &str -> (fn(&Path, &str) -> Result<String, String> ! e) -> Result<String, Refusal> ! fail Refusal + mut a + mut at + mut b + mut head + mut i + mut j + mut open + mut table + mut tail + diverge + e @ path shared, rewrite shared, page shared, before shared, done shared, text shared, sidecar shared
moved_across : GateShape -> Refusal -> Refusal @ shape shared, refusal owned
whole_file : String -> Refusal @ reason owned
shaped : GateShape -> &[voltaic_diag::Code] -> &[(String, String)] -> &Path -> &str -> &str -> Gate @ shape shared, admits shared, renames shared, path owned, original shared, migrated owned
built : &Path -> &str -> Gate @ path shared, migrated shared
shaped_rust : GateShape -> &[(String, String)] -> &str -> &str -> Gate @ shape shared, renames owned, before owned, after owned
in_order : &str -> &str -> Gate @ before shared, after shared
sidecar_kept : GateShape -> &[voltaic_diag::Code] -> &Rewritten -> &Path -> &str -> &str -> (fn(&Path, &str) -> Result<String, String> ! e) -> Result<(), Refusal> ! fail Refusal + e @ shape shared, admits shared, done shared, path shared, before shared, after shared, sidecar shared
without_dropped : &str -> &str -> &[String] -> String @ was shared, now shared, dropped shared
without_gained : &str -> &str -> &[String] -> String @ now shared, was shared, dropped shared
names_in_fact : &str -> &str -> bool @ line shared, name shared
in_line_order : &str -> String @ text shared
fixpoint : &str -> bool @ text shared
built_both : &Path -> &str -> Option<(String, String)> ! none @ path shared, text shared
canonical : &str -> &str -> String ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + diverge @ before shared, after shared
changed_runs : &[&str] -> &[&str] -> Vec<bool> ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + diverge @ was shared, now shared
reaches : &[bool] -> &[&str] -> &Hunk -> bool @ near shared, now shared, hunk shared
spliced : &Path -> &str -> &str -> &str -> Result<String, Refusal> ! fail Refusal + mut a + mut at + mut b + mut head + mut i + mut j + mut open + mut table + mut tail + diverge @ path shared, page shared, before shared, after shared
prose_touched : usize -> Refusal @ line owned
blocks_of : &Path -> &str -> Vec<(usize, usize)> @ path shared, page owned
inside_one : &[(usize, usize)] -> &Hunk -> bool @ blocks shared, hunk shared
prose_of : &Path -> &str -> Vec<String> @ path shared, page shared
hunks : &[&str] -> &[&str] -> Vec<Hunk> ! mut a + mut b + mut head + mut i + mut j + mut open + mut table + mut tail + diverge @ was shared, now shared
middle : &[&str] -> &[&str] -> usize -> Vec<Hunk> ! mut a + mut b + mut i + mut j + mut open + mut table + diverge @ was shared, now shared, offset shared
hunk_of : usize -> (usize, usize) -> usize -> &[&str] -> usize -> Hunk @ offset shared, from shared, a shared, now shared, b shared
selected : Option<&str> -> Option<&str> -> Result<Vec<Rewrite>, String> ! fail String @ only shared, upto shared
unknown_rewrite : &[Rewrite] -> &str -> String @ among shared, name shared
Difference.name field
Difference.accepts field
GateShape.0 field
Refusal.line field
Refusal.reason field
Rewritten.text field
Rewritten.renames field
Rewritten.dropped field
Rewritten.manual field
Rewrite.name field
Rewrite.ticket field
Rewrite.reads field
Rewrite.gate field
Rewrite.admits field
Rewrite.run field
Stopped.rewrite field
Stopped.refusal field
Outcome.text field
Outcome.applied field
Outcome.ran field
Outcome.stopped field
Outcome.manual field
Hunk.start field
Hunk.end field
Hunk.lines field
Reads.Syntax variant 0
Reads.Resolver variant 0
Reads.Lattice variant 0
Reads.Row variant 0
GateShape.Identical variant 0
GateShape.AlphaIdentical variant 0
GateShape.NamedDifference variant 1
GateShape.ItemSet variant 0
GateShape.BoundsHoisted variant 0
GateShape.Tests variant 0
hash vh1:41713c2ff77799e03116ea062d37cd897429548f233f608a7fe3bc50b8368073 Reads
hash vh1:1a69a73951007680b59ff534be319aef7f7971eb51d33a3efe7285019632841d Difference
hash vh1:b4a02a7ded89d28cdb7fcd5e60cdad03b94e1d931174d7d7246d293f5eabbbfc GateShape
hash vh1:10dcfc06490b39e563866d68625474b7f7e64580134a8c2d34e4f891a2322318 Refusal
hash vh1:bd4227ff3cf86cfe4d83bc67fa7a02554ac558dfda11d7c39ac1dfded5baa762 Rewritten
hash vh1:60bb60891a52aecdd14fd37b49c5f986e6fb3822d37100e11471f490348df761 Rewrite
hash vh1:0481420f2c594193537c72b674ac1c26d7040ebfcd39ede468ec91ff56be2036 Stopped
hash vh1:524e1012cda44943ab0125a190d31137070f1efd5f406f78d90643556d4e9060 Outcome
hash vh1:6f3c9e7a8df8326e1f35cf737524520b28aa26133d109a16a1f79013df59b0e7 migrate_text
hash vh1:cc9446ed79155f5625a0394bcc78f1b22ad3076a00f059f1b84bdb1af7622291 migrate_after
hash vh1:adf03a559902fc1387ff45bc52c985a3cd2b17c24a64671c7f9dec7240af3132 ledger_path
hash vh1:d724ed6fc99a473f5c84959663cb67ba1da47cfd8775523142825dd20933d254 ledger_of
hash vh1:ea7d090d7a449d36e88cd8c3f752e46a6207b4125574c84adc456ef615cc908c write_ledger
hash vh1:8ea0c30c8a11ef4ca6fc74223eae1ce32ac96df3602fad8c7ca3a3e8de195625 step
hash vh1:c5602a9476f8a1bf4a310f3976b91e0a26208a342e9a4b94b11108e988f24cd9 shaped
hash vh1:d3e7d64d15182ee1291d52c47067c8db898623838bdb472aad4f60878fa718cc shaped_rust
hash vh1:49452a2ff5c56bdb41608bfa5e01fb7b283291ae6cc7e9e38f6d1233aa3b8b15 fixpoint
hash vh1:30fd55c31714fc20097adf20b6d403d699531a5efbb4f6bde1b1a5078ca5d67a built_both
hash vh1:d2bd9416f83df88f5aea311259bc39054ec50dcddc1979c49e69baf2c6dca6cd canonical
hash vh1:15410aec11e4ce6088448c4ffcb2bb24654c6ce04b903eb68bbbdcc67126bac6 spliced
hash vh1:bb8401b6add1c2751d34dddfb023ac33c80f13b5632fd0609749ebb3c9f179b8 prose_of
hash vh1:cca048b713d6c32877a4327c1e2982a2e10533b9553a6c91a8e382f9436e076d Hunk
hash vh1:63d9e4356ff5151e23971c4de71068276ad1d7e0507aa2893cf2d9e06749c8e6 hunks
hash vh1:305d31627424dd5db1e5f403de16b62aee71fddd62fabf84c28bb91a049df2f9 selected
