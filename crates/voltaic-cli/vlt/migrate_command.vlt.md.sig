# voltaic interface 1.0 — generated, do not edit
edition 4.0
migrate_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut dry_run + mut from + mut headers + mut imports + mut interpolation + mut json + mut last + mut left + mut members + mut only + mut original + mut propagate + mut receivers + mut respell_it + mut review + mut simplify + mut strict + mut upto + mut wants_only + mut wants_original + mut wants_review + mut wants_until + mut written + diverge @ args shared
checked : &Path -> &Verdict -> String @ path shared, verdict shared
file_json : &str -> &Verdict -> Map<String, Value> @ shown shared, verdict shared
report : &Path -> &Verdict -> () ! io @ path shared, verdict shared
migrate_one : &Path -> &str -> &Verdict -> bool -> &Option<PathBuf> -> Result<(bool, Option<String>), String> ! fail String + io @ path shared, source shared, verdict shared, strict shared, original shared
relowered_note : &str -> String -> String @ source shared, reason owned
both_readings : String -> Option<String> -> String @ reason owned, other shared
fourth : &Path -> &str -> &[voltaic_driver::Rewrite] -> &MigrateArgs -> &mut Map<String, Value> -> Result<bool, String> ! fail String + io @ path shared, source shared, rewrites shared, parsed shared, entry shared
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
hash vh1:67eb55047cab106c05dacc1f1b4b1d1cc887fc0ae6bc9ec32e9b91a270222368 REMOVED_IN
hash vh1:c95c0bd97f12308446f96407b306b3ae15aa1d947e1ad39cd0830260d420aed0 MigrateArgs
hash vh1:2155b2f13c2f78fd04ca9594418334e16186b10ebdfb010caeb930ea3da8ceba migrate_command
hash vh1:b7b8db6e5291e9f07a90744b8a195c1b2e046840a1112392e20a5b63a7b08950 checked
hash vh1:662915f8f865e5de613b210a0a318c524ce96611cf9367467ad1e6060674cab0 RELOWERED
hash vh1:a6c89a1a2b12265544012832fe8b864e596981de4a431d14a0271c41d758a50d rewritten
hash vh1:7ffa7e09150226385527bd1079b948ace099b69827592ff1e0be2c31d22eae05 unheader_one
hash vh1:ca5d8e56ece01bf3a8e339f6e81093ce47cdef9e5ea71c3a167fc081251fa591 spliced
hash vh1:c7bad8a3e9b82b1c84dcafdcfefd9c3c4f717666f6f25708487a6bb0df25f777 compared
hash vh1:e4adf912c17395cf9c230e0a96a34755c91b01c8bc6e4c0e2890b256cca621f9 judged
hash vh1:571c9989389135a3e945a5da88dab4bde8b8599c747b64edc43806bf495cd820 settled
hash vh1:f6a8ee49360e8bdae651170f1ef84a58ca46b903edca366348d6a082fa35c041 recorded_beside
hash vh1:aaaeb5bd8544b38d5d101825ce70360b01a18d317d404eccee68b2cd0d5704a7 replace
hash vh1:e44a1d62560964fdd98a68152f9261026caace0d73e703bb957bff93429009ee sources
hash vh1:6e6122c50981afc7d1c70641506d145daaa2270e47cf9a8865257fc10beb2b14 crossed
hash vh1:8734cc71a68b6cdb556328cd5bda53d769d6580150a3a96effc7374d7b150681 is_source
hash vh1:45ebac1328b9e345b6a3e9c1e8708cc5436a58284379780af1fcac482bfc54a2 sdx_note
hash vh1:15da4ba0b648d984cf9e2f2e432e1a05fa6270455238ec73194b69260250195b parse_migrate_args
