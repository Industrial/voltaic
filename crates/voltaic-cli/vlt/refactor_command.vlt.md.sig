# voltaic 2 signature sidecar — generated, do not edit
parse_refactor_args : &[String] -> Result<RefactorArgs, String> ! fail String + mut dry_run + mut json @ args shared
refactor_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut certificate + mut dotted + mut dry_run + mut from + mut json + mut k + mut line + mut row + mut seen + mut start + mut taken + mut unchanged + diverge @ args shared
written : &[Edit] -> Result<(), String> ! fail String + io @ edits shared
refused : &str -> String @ reason shared
renamed : &str -> &str -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut certificate + mut dotted + mut from + mut row + mut seen + mut start + mut taken + mut unchanged + diverge @ place shared, wanted owned
certified : &[Edit] -> &str -> &str -> Result<Certificate, String> ! fail String + mut unchanged @ edits shared, old shared, wanted shared
place_of : &str -> Result<(PathBuf, usize, usize), String> ! fail String + io @ place owned
word_at : &str -> &str -> Option<usize> ! none @ text shared, name shared
position_of : &str -> Result<(PathBuf, usize, usize), String> ! fail String @ place shared
offset_at : &str -> usize -> usize -> Option<usize> ! none + mut row + mut start + mut taken + diverge @ text shared, line shared, column shared
raw_offset : &str -> &str -> usize -> usize ! mut seen + mut start + diverge @ raw shared, text shared, at shared
replaced : &str -> &[(usize, usize)] -> &str -> String ! mut from @ text shared, spans shared, wanted shared
publishes_name : &Path -> &str -> bool ! io @ path shared, name shared
importers : &Path -> &str -> Vec<PathBuf> ! io @ path shared, name shared
imports_from : &str -> &str -> &str -> bool @ line shared, stem shared, name shared
word_in : &str -> &str -> bool @ text shared, name shared
importer_edit : &Path -> &str -> &str -> Result<Option<Edit>, String> ! fail String + none + io + mut dotted + mut from + mut seen + mut start + diverge @ path shared, old shared, wanted owned
ident_of : &TokenKind -> Option<&str> ! none @ __vlt_a0 shared
on_import_line : &str -> usize -> bool @ text shared, at shared
reordered : &str -> &[String] -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut at + mut k + mut seen + mut start + diverge @ file shared, names shared
carried : &str -> bool -> usize -> usize ! mut at + diverge @ raw shared, literate shared, start owned
printed : &str -> &[Edit] -> &Certificate -> bool -> () ! io + mut line + diverge @ kind shared, edits shared, certificate shared, wrote shared
document : &str -> &[Edit] -> &Certificate -> bool -> Value @ kind shared, edits shared, certificate shared, wrote shared
file_json : &Edit -> bool -> Value @ edit shared, wrote shared
strings : &[String] -> Value @ every shared
refusal_document : &str -> &str -> Value @ place shared, message shared
RefactorArgs.kind field
RefactorArgs.words field
RefactorArgs.dry_run field
RefactorArgs.json field
Edit.path field
Edit.before field
Edit.after field
Certificate.identity field
Certificate.substitution field
Certificate.unchanged field
Certificate.moved field
Certificate.removed field
Certificate.added field
Certificate.semver field
