# voltaic 2 signature sidecar — generated, do not edit
migrate_text : &Path -> &str -> &[Rewrite] -> (fn(&Path, &str) -> Result<String, String> ! e) -> Outcome ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + mut text + diverge + e @ path shared, page shared, rewrites shared, sidecar shared
migrate_after : &Path -> &str -> &[Rewrite] -> (fn(&Path, &str) -> Result<String, String> ! e) -> &[(String, bool)] -> Outcome ! mut a + mut at + mut b + mut changed + mut end + mut grown + mut head + mut i + mut j + mut near + mut open + mut shrunk + mut start + mut table + mut tail + mut text + diverge + e @ path shared, page shared, rewrites shared, sidecar shared, history shared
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
