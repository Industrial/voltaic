# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_refactor_args : &[String] -> Result<RefactorArgs, String> ! fail String + mut bad + mut dry_run + mut json @ args shared
refactor_command : &[String] -> Result<(), String> ! fail String + io + mut at + mut bad + mut certificate + mut dotted + mut dry_run + mut found + mut from + mut json + mut k + mut line + mut refusal + mut row + mut seen + mut start + mut taken + mut unchanged + diverge @ args shared
written : &[Edit] -> Result<(), String> ! fail String + io @ edits shared
refused : &str -> String @ reason shared
renamed : &str -> &str -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut certificate + mut dotted + mut found + mut from + mut refusal + mut row + mut seen + mut start + mut taken + mut unchanged + diverge @ place shared, wanted owned
certified : &[Edit] -> &str -> &str -> Result<Certificate, String> ! fail String + mut refusal + mut unchanged @ edits shared, old shared, wanted shared
place_of : &str -> Result<(PathBuf, usize, usize), String> ! fail String + io + mut found @ place owned
word_at : &str -> &str -> Option<usize> ! none + mut found @ text shared, name shared
position_of : &str -> Result<(PathBuf, usize, usize), String> ! fail String @ place shared
offset_at : &str -> usize -> usize -> Option<usize> ! none + mut found + mut row + mut start + mut taken + diverge @ text shared, line shared, column shared
raw_offset : &str -> &str -> usize -> usize ! mut seen + mut start + diverge @ raw shared, text shared, at shared
replaced : &str -> &[(usize, usize)] -> &str -> String ! mut from @ text shared, spans shared, wanted shared
publishes_name : &Path -> &str -> bool ! io @ path shared, name shared
importers : &Path -> &str -> Vec<PathBuf> ! io @ path shared, name shared
imports_from : &str -> &str -> &str -> bool ! mut found @ line shared, stem shared, name shared
word_in : &str -> &str -> bool ! mut found @ text shared, name shared
importer_edit : &Path -> &str -> &str -> Result<Option<Edit>, String> ! fail String + none + io + mut dotted + mut from + mut seen + mut start + diverge @ path shared, old shared, wanted owned
ident_of : &TokenKind -> Option<&str> ! none @ __vlt_a0 shared
on_import_line : &str -> usize -> bool @ text shared, at shared
reordered : &str -> &[String] -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut at + mut k + mut refusal + mut seen + mut start + diverge @ file shared, names shared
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
hash vh1:99e651c986afb2f4d9c17fdc98151db5c433deec2849b336d137a0f14516a0cb RefactorArgs
hash vh1:aefdad37365f549ac9b1f149a9ff25a4a8fba0df5b077ca3019067dc0f84d244 parse_refactor_args
hash vh1:553514e941f3c864b57220f20e93628d39c8ef3f454717fdaed99f28779cb2e3 Edit
hash vh1:7fc46723403070981d74ce944d55ffead6378ec42378216e35309bd6aa75eaa6 Certificate
hash vh1:8c931283ee11f57b41a202ca4489b136a9c1dbcb93232bae7521a6bdf2558c42 refactor_command
hash vh1:6bc69c0892b128170b164f89e3854217e0a8445df3b40504b901a2489bb1149b refused
hash vh1:a5ea0f8587e11b19654c9fcce2b2e96c230a0f82d8e647152dda4d2ab9f68028 position_of
hash vh1:8ed473dd83c374dbf44b577ed103852dd82cc2ce404040136905ec2aa162c541 offset_at
hash vh1:d45cc8e57fdcb78347a125d41c49af6769ad182ac6692d057a6423511d511447 raw_offset
hash vh1:74403ceef947ec6f6c8b5f2bcf09a4d25ef3ed246083e21901333e89537b8d31 replaced
hash vh1:d5a7276b3eb7bb983cb9ec8c953aa54121b8439f2a8308e5262ea40ca8071e74 carried
