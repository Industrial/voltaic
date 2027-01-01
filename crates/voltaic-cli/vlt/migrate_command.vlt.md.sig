# voltaic interface 1.0 — generated, do not edit
edition 4.0
migrate_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut dry_run + mut from + mut headers + mut imports + mut interpolation + mut json + mut last + mut left + mut members + mut only + mut original + mut partly + mut propagate + mut receivers + mut respell_it + mut review + mut simplify + mut strict + mut upto + mut wants_crates + mut wants_only + mut wants_original + mut wants_review + mut wants_until + mut whole + mut written + diverge @ args shared
written_and_partly : &[Value] -> (usize, usize) ! mut partly + mut whole @ entries shared
checked : &Path -> &Verdict -> String @ path shared, verdict shared
file_json : &str -> &Verdict -> Map<String, Value> @ shown shared, verdict shared
report : &Path -> &Verdict -> () ! io @ path shared, verdict shared
migrate_one : &Path -> &str -> &Verdict -> bool -> &Option<PathBuf> -> Result<(bool, Option<String>), String> ! fail String + io @ path shared, source shared, verdict shared, strict shared, original shared
relowered_note : &str -> String -> String @ source shared, reason owned
both_readings : String -> Option<String> -> String @ reason owned, __vlt_a1 shared
fourth : &Path -> &str -> &[voltaic_driver::Rewrite] -> &MigrateArgs -> &mut Map<String, Value> -> Result<bool, String> ! fail String + io @ path shared, source shared, rewrites shared, parsed shared, entry shared
site_left : &(&str, voltaic_driver::Refusal) -> String @ site shared
sites_left : &[Value] -> usize @ entries shared
inner_shadows_renamed : &Path -> &[voltaic_driver::Rewrite] -> &MigrateArgs -> &mut Map<String, Value> -> Result<bool, String> ! fail String + io @ path shared, selected shared, parsed shared, entry shared
sidecar_rendered : &Path -> &str -> Result<String, String> ! fail String @ path shared, text shared
refusal_noted : &str -> &String -> bool -> &mut Map<String, Value> -> String ! io @ shown shared, reason shared, json shared, entry shared
migrated_from : &Path -> &str -> &str -> bool -> &Option<PathBuf> -> Result<(bool, Option<String>), String> ! fail String + io @ path shared, source shared, spelled shared, strict shared, original shared
rewritten : &Path -> &str -> Result<String, String> ! fail String @ path shared, source shared
interpolation_gate : &Path -> &str -> bool -> &Option<PathBuf> -> Result<Option<String>, String> ! fail String + io @ path shared, moved shared, strict shared, original shared
interpolation_files : &[PathBuf] -> bool -> bool -> &Option<PathBuf> -> Result<(), String> ! fail String + io + mut left + mut written @ files shared, dry_run shared, strict shared, original shared
unheader_files : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut at + mut from + mut last + mut written + diverge @ files shared, dry_run shared
unheader_one : &PathBuf -> bool -> Result<bool, String> ! fail String + io + mut at + mut from + mut last + diverge @ path shared, dry_run shared
spliced : &str -> &[voltaic_driver::Spread] -> String ! mut at + mut from + mut last + diverge @ source shared, spreads shared
block_end : &str -> usize -> usize -> usize -> usize ! mut at + mut last + diverge @ source shared, start shared, end shared, column shared
comment_lines : &str -> usize @ text shared
members_text : &voltaic_driver::Spread -> &str -> usize -> String @ spread shared, source shared, column shared
compared : &Path -> &str -> &str -> Result<Option<String>, String> ! fail String @ path shared, original shared, migrated shared
unformatted : &Path -> &str -> String -> String @ path shared, source shared, reason owned
unreadable : &Path -> &str -> &voltaic_parser::ParseFailure -> String @ path shared, source shared, failure shared
judged : &Path -> &str -> &str -> bool -> &Option<PathBuf> -> Result<Option<String>, String> ! fail String + io @ path owned, original owned, migrated owned, strict owned, binary shared
spelling_note : &Path -> &str -> &str -> bool -> Option<String> ! none @ path shared, original shared, migrated shared, strict shared
settled : &str -> bool @ text shared
settled_keeping_ladders : &str -> bool @ text shared
sidecar_change : &Path -> &str -> &str -> Result<Option<String>, String> ! fail String @ path shared, original shared, migrated shared
sidecar_difference : &Path -> &str -> &str -> Result<Option<String>, String> ! fail String @ path shared, was shared, migrated shared
rendered_part : &str -> String @ text shared
recorded_sidecar : &Path -> Option<String> ! none + io @ path shared
staged_sidecar : &Path -> &Path -> &Path -> Option<String> ! none + io @ binary shared, path shared, staged shared
recorded_note : &Path -> &str -> Option<String> -> Result<Option<String>, String> ! fail String @ path shared, migrated shared, __vlt_a2 shared
original_record : &Path -> &Path -> Result<(String, Option<String>), String> ! io @ binary shared, path shared
built_in : &Path -> &Path -> &Path -> Result<(String, Option<String>), String> ! fail String + io @ binary shared, path shared, scratch shared
recorded_gate : &Path -> &str -> bool -> &Option<PathBuf> -> Result<Option<String>, String> ! fail String + io @ path shared, migrated shared, strict shared, original shared
recorded_beside : &Path -> Option<PathBuf> ! none @ path shared
replace : &Path -> &str -> Result<(), String> ! fail String + io @ target shared, text shared
sources : &[PathBuf] -> Result<Vec<PathBuf>, String> ! fail String + io + diverge @ inputs shared
walk_into : &Path -> &mut Vec<PathBuf> -> Result<(), String> ! fail String + io + diverge @ dir shared, found shared
uncrossed : &[PathBuf] -> Vec<PathBuf> -> Vec<PathBuf> @ inputs shared, files shared
crossed : &Path -> bool ! io @ path shared
crossed_row : &str -> &str -> bool @ line shared, name shared
is_source : &Path -> bool @ path shared
sdx_note : &Path -> Option<String> ! none @ path shared
parse_migrate_args : &[String] -> Result<MigrateArgs, String> ! fail String + mut dry_run + mut headers + mut imports + mut interpolation + mut json + mut members + mut only + mut original + mut propagate + mut receivers + mut respell_it + mut review + mut simplify + mut strict + mut upto + mut wants_crates + mut wants_only + mut wants_original + mut wants_review + mut wants_until @ args shared
crate_name : &str -> Option<String> ! none @ name shared
REMOVED_IN : &str
RELOWERED : &str
MigrateArgs.inputs field
MigrateArgs.dry_run field
MigrateArgs.simplify field
MigrateArgs.review field
MigrateArgs.headers field
MigrateArgs.imports field
MigrateArgs.propagate field
MigrateArgs.interpolation field
MigrateArgs.members field
MigrateArgs.respell_it field
MigrateArgs.receivers field
MigrateArgs.strict field
MigrateArgs.original field
MigrateArgs.json field
MigrateArgs.only field
MigrateArgs.upto field
MigrateArgs.crates field
hash vh1:c89c9a9aed89582ed8528c0d4bfb1396b1cd1c5922adb554c7ddfb8ff0f64054 REMOVED_IN
hash vh1:5306e12a566689840e7f16440539a7438adf9a8c961ab4b6397832ff66cfd00e MigrateArgs
hash vh1:85efc07f74afa08bcc43641707a6bf7236f7168e4f0293b158b49795d83ac564 migrate_command
hash vh1:5283ded0cda3fcf5c067511c3e12d2f84dfd8138bfad9449619bf55386179b9e checked
hash vh1:a8eefe0e8823020f4fb2917ebee70802644172090258326986558a09064ebb72 RELOWERED
hash vh1:cb7284a2ab1edd55182cf0ff92219f869f75aa37fe40811da82ed8cb1c7c7a37 rewritten
hash vh1:000fbd243f8b81bbd3dfe4ef88c689ce198085ebcc5790a97629b2e1bfaefa41 unheader_one
hash vh1:e9a0ebd00be407034e95212ed9354f22c4a1a872494ee562845c65d476c74841 spliced
hash vh1:5d29dfc88708f255c209a08577028588776450fa9d760f537a6f729b1dff0742 compared
hash vh1:132dafa38e8fd1e254d48772b9b35f20e2d071651b48ccbbf84bb396fa673af1 judged
hash vh1:f4d49f8424263be0534696488dd9173eedad168052f7549da1063d731f719d4a settled
hash vh1:f6a8ee49360e8bdae651170f1ef84a58ca46b903edca366348d6a082fa35c041 recorded_beside
hash vh1:7583b1d8c48f7425dfe5212b7fee3044be3e3c28376a3e80c1999f4b1d7d9c04 replace
hash vh1:5ef101e026efe655d1efeec138a860ab49bdd32ca5241fd48570af7179db9fca sources
hash vh1:da6fe567139105cbd5efa80ac1dd38ca9636f2bcc360eae0c8488e74b71a53d5 crossed
hash vh1:512094ceb1ddff5a2469db27ad3c14e9bf3e91b982b2414be23b3593547dd7a9 is_source
hash vh1:46224863066b029d2293c3aa15f38f645cb939ae6c09ece7b4b5e60db2f75a14 sdx_note
hash vh1:b7a11a0f5991f4d9d3e65fec7204f3aaaf8b31504ecd4e946b26d50596d7666b parse_migrate_args
