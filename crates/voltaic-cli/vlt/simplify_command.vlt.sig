# voltaic 2 signature sidecar — generated, do not edit
simplify_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut current + mut deleted + mut end + mut exported + mut from + mut rest + mut written + diverge @ files shared, dry_run shared
simplified : &Path -> &str -> Result<Simplified, String> ! fail String + mut current + mut deleted + mut end + mut exported + mut from + mut rest + mut written + diverge @ path shared, source shared
keeps_the_rust : &Path -> &str -> &str -> bool @ path shared, before shared, candidate shared
signature_at : &str -> usize -> Option<usize> ! none @ text shared, from shared
is_signature : &[&str] -> usize -> bool ! mut end + mut exported + mut rest @ lines shared, index shared
signature_parts : &str -> Option<Head> ! none + mut end + mut exported + mut rest @ line shared
in_instance : &[&str] -> usize -> bool @ lines shared, index shared
without_signature : &str -> usize -> String ! mut end + mut exported + mut rest @ text shared, at shared
Simplified.text field
Simplified.written field
Simplified.deleted field
Head.pad field
Head.exported field
Head.name field
