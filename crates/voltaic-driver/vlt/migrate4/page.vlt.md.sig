# voltaic interface 1.0 — generated, do not edit
edition 4.0
migrate_text : &Path -> &str -> &[Rewrite] -> (fn(&Path, &str) -> Result<String, String> ! e) -> Outcome ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut hole + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + mut text + diverge + e @ path shared, page shared, rewrites shared, sidecar shared
migrate_after : &Path -> &str -> &[Rewrite] -> (fn(&Path, &str) -> Result<String, String> ! e) -> &[(String, bool)] -> Outcome ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut hole + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + mut text + diverge + e @ path shared, page shared, rewrites shared, sidecar shared, history shared
reading_for : &str -> &[(String, bool)] -> Option<voltaic_lattice::PropagationReading> ! none @ name shared, ran shared
rank : &str -> Option<usize> ! none @ name shared
out_of_order : &str -> &[(String, bool)] -> Option<Refusal> ! none @ name shared, ran shared
ledger_path : &Path -> PathBuf @ path shared
ledger_of : &Path -> Vec<(String, bool)> ! io @ path shared
ledger_line : &str -> Option<(String, bool)> ! none @ line shared
write_ledger : &Path -> &[(String, bool)] -> Result<(), String> ! fail String + io @ path shared, ran shared
step : &Path -> &Rewrite -> &str -> (fn(&Path, &str) -> Result<String, String> ! e) -> Result<(String, Vec<Refusal>), Refusal> ! fail Refusal + mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut hole + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + diverge + e @ path shared, rewrite shared, page shared, sidecar shared
relined : &str -> &str -> Vec<Refusal> -> Vec<Refusal> ! mut a + mut b + mut head + mut i + mut j + mut open + mut table + mut tail + diverge @ was shared, now shared, sites shared
moved_line : &[Hunk] -> usize -> usize ! mut grown + mut shrunk @ changes shared, line shared
gated : &Path -> &Rewrite -> &str -> &str -> &Rewritten -> &str -> (fn(&Path, &str) -> Result<String, String> ! e) -> Result<String, Refusal> ! fail Refusal + mut a + mut at + mut b + mut head + mut hole + mut i + mut j + mut open + mut table + mut tail + diverge + e @ path shared, rewrite shared, page shared, before shared, done shared, text shared, sidecar shared
moved_across : GateShape -> Refusal -> Refusal @ shape shared, refusal owned
whole_file : String -> Refusal @ reason owned
shaped : GateShape -> &[voltaic_diag::Code] -> &[(String, String)] -> &Path -> &str -> &str -> Gate @ shape shared, admits shared, renames shared, path owned, original shared, migrated owned
unbuilt : &Path -> &str -> &str -> bool @ path shared, original shared, migrated shared
built : &Path -> &str -> Gate @ path shared, migrated shared
shaped_rust : GateShape -> &[(String, String)] -> &str -> &str -> Gate @ shape shared, renames owned, before owned, after owned
in_order : &str -> &str -> Gate @ before shared, after shared
sidecar_kept : GateShape -> &[voltaic_diag::Code] -> &Rewritten -> &Path -> &str -> &str -> (fn(&Path, &str) -> Result<String, String> ! e) -> Result<(), Refusal> ! fail Refusal + mut hole + e @ shape shared, admits shared, done shared, path shared, before shared, after shared, sidecar shared
without_dropped : &str -> &str -> &[String] -> String @ was shared, now shared, dropped shared
without_gained : &str -> &str -> &[String] -> String @ now shared, was shared, dropped shared
names_in_fact : &str -> &str -> bool @ line shared, name shared
holes_renamed : &str -> String ! mut hole @ text shared
holes_in_line : &str -> String ! mut hole @ line shared
hole_number : &mut Vec<String> -> &str -> String @ seen shared, digits shared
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
GateShape.Respelled variant 0
hash vh1:41713c2ff77799e03116ea062d37cd897429548f233f608a7fe3bc50b8368073 Reads
hash vh1:1a69a73951007680b59ff534be319aef7f7971eb51d33a3efe7285019632841d Difference
hash vh1:a39b8b3adfb7cebbe14cd049f766cedd8ab8c5b121d89faeb7697bc615cceba7 GateShape
hash vh1:10dcfc06490b39e563866d68625474b7f7e64580134a8c2d34e4f891a2322318 Refusal
hash vh1:bd4227ff3cf86cfe4d83bc67fa7a02554ac558dfda11d7c39ac1dfded5baa762 Rewritten
hash vh1:60bb60891a52aecdd14fd37b49c5f986e6fb3822d37100e11471f490348df761 Rewrite
hash vh1:0481420f2c594193537c72b674ac1c26d7040ebfcd39ede468ec91ff56be2036 Stopped
hash vh1:524e1012cda44943ab0125a190d31137070f1efd5f406f78d90643556d4e9060 Outcome
hash vh1:4d154d33e64237e5ee35bda82951091942eed0246f56035e5fce520facd5b5b3 migrate_text
hash vh1:ac3e33617aed9f6806716ec222befab13c1efa0bfc9a9249b60a606baf2951f3 migrate_after
hash vh1:adf03a559902fc1387ff45bc52c985a3cd2b17c24a64671c7f9dec7240af3132 ledger_path
hash vh1:f4012a972acabb8d554901b4a29b7cfbb0e4f62f17d611dfa21320a74e9de8d0 ledger_of
hash vh1:ea7d090d7a449d36e88cd8c3f752e46a6207b4125574c84adc456ef615cc908c write_ledger
hash vh1:92496a855585ef16598e5980a43a08883a9d4b18ff642c60f6205c4c787b19af step
hash vh1:53cdd4dc16ddcbf8fcb47f3a59b46dd1da8f59c98b1e0dd5436dc34f0e71a8dc shaped
hash vh1:c07863a16c15bfafcc53992d5aac1ed720a3b97b4fbd94f369164edbffa42576 shaped_rust
hash vh1:b7558f3fb5763d3686277f6035569d0d3438eacd5c7c43a3ff6c825f0cf6dfce fixpoint
hash vh1:eff180e015a68c3b916f8eda7c37d3a83b3951312010e135f86ed368bd369988 built_both
hash vh1:76389b330bf851116f19613e54b5ea5c206ee55c6bd8b8fd43af907426a1f07f canonical
hash vh1:3ca4e783ebebcb13cc6562c165a26b241c6bc69057bd16b437e442f98b2901c1 spliced
hash vh1:bb8401b6add1c2751d34dddfb023ac33c80f13b5632fd0609749ebb3c9f179b8 prose_of
hash vh1:cca048b713d6c32877a4327c1e2982a2e10533b9553a6c91a8e382f9436e076d Hunk
hash vh1:63d9e4356ff5151e23971c4de71068276ad1d7e0507aa2893cf2d9e06749c8e6 hunks
hash vh1:61cc2b121b6867a039ceb5365347b805a53f9db29e9864b44d374cba3c20a382 selected
