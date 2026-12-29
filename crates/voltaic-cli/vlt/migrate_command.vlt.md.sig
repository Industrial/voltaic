# voltaic 2 signature sidecar — generated, do not edit
migrate_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut dry_run + mut from + mut headers + mut imports + mut interpolation + mut json + mut last + mut left + mut members + mut only + mut original + mut partly + mut propagate + mut receivers + mut respell_it + mut review + mut simplify + mut strict + mut upto + mut wants_only + mut wants_original + mut wants_review + mut wants_until + mut whole + mut written + diverge @ args shared
written_and_partly : &[Value] -> (usize, usize) ! mut partly + mut whole @ entries shared
checked : &Path -> &Verdict -> String @ path shared, verdict shared
file_json : &str -> &Verdict -> Map<String, Value> @ shown shared, verdict shared
report : &Path -> &Verdict -> () ! io @ path shared, verdict shared
migrate_one : &Path -> &str -> &Verdict -> bool -> &Option<PathBuf> -> Result<(bool, Option<String>), String> ! fail String + io @ path shared, source shared, verdict shared, strict shared, original shared
relowered_note : &str -> String -> String @ source shared, reason owned
both_readings : String -> Option<String> -> String @ reason owned, other shared
fourth : &Path -> &str -> &[voltaic_driver::Rewrite] -> &MigrateArgs -> &mut Map<String, Value> -> Result<bool, String> ! fail String + io @ path shared, source shared, rewrites shared, parsed shared, entry shared
site_left : &(&str, voltaic_driver::Refusal) -> String @ site shared
sites_left : &[Value] -> usize @ entries shared
inner_shadows_renamed : &Path -> &MigrateArgs -> &mut Map<String, Value> -> Result<bool, String> ! fail String + io @ path shared, parsed shared, entry shared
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
compounded_alike : &Path -> &str -> &str -> bool @ path shared, original shared, migrated shared
recorded_alike : &Path -> &str -> &str -> bool @ path shared, recorded shared, migrated shared
compounded : &str -> String @ text shared
compound_line : &str -> String @ line shared
compound_with : &str -> &str -> &str -> &str -> Option<String> ! none @ indent shared, place shared, rest shared, op shared
regrouped : &str -> Vec<String> @ text shared
uncommented : &str -> String @ text shared
unformatted : &Path -> &str -> String -> String @ path shared, source shared, reason owned
unreadable : &Path -> &str -> &voltaic_parser::ParseFailure -> String @ path shared, source shared, failure shared
judged : &Path -> &str -> &str -> bool -> &Option<PathBuf> -> Result<Option<String>, String> ! fail String + io @ path owned, original owned, migrated owned, strict owned, binary shared
spelling_note : &Path -> &str -> &str -> bool -> Option<String> ! none @ path shared, original shared, migrated shared, strict shared
settled : &str -> bool @ text shared
settled_keeping_ladders : &str -> bool @ text shared
sidecar_change : &Path -> &str -> &str -> Result<Option<String>, String> ! fail String + io @ path shared, original shared, migrated shared
sidecar_difference : &Path -> &str -> &str -> Result<Option<String>, String> ! fail String + io @ path shared, was shared, migrated shared
rendered_part : &str -> String @ text shared
recorded_sidecar : &Path -> Option<String> ! none + io @ path shared
staged_sidecar : &Path -> &Path -> &Path -> Option<String> ! none + io @ binary shared, path shared, staged shared
recorded_note : &Path -> &str -> Option<String> -> Result<Option<String>, String> ! fail String + io @ path shared, migrated shared, sidecar shared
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
parse_migrate_args : &[String] -> Result<MigrateArgs, String> ! fail String + mut dry_run + mut headers + mut imports + mut interpolation + mut json + mut members + mut only + mut original + mut propagate + mut receivers + mut respell_it + mut review + mut simplify + mut strict + mut upto + mut wants_only + mut wants_original + mut wants_review + mut wants_until @ args shared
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
