# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_refactor_args : &[String] -> Result<RefactorArgs, String> ! fail String @ args shared
refactor_flag : &mut RefactorArgs -> &str -> Result<(), String> ! fail String + mut parsed @ parsed unique, arg shared
refactor_command : &[String] -> Result<(), String> ! fail String + io + mut certificate + mut dotted + mut from + mut k + mut line + mut row + mut seen + mut start + diverge @ args shared
written : &[Edit] -> Result<(), String> ! fail String + io @ edits shared
refused : &str -> String @ reason shared
renamed : &str -> &str -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut certificate + mut dotted + mut from + mut row + mut seen + mut start + diverge @ place shared, wanted owned
certified : &[Edit] -> &str -> &str -> Result<Certificate, String> ! fail String @ edits shared, old shared, wanted shared
tallied : &Edit -> &[(String, String)] -> Result<(usize, Vec<String>), String> ! fail String @ edit shared, renames shared
place_of : &str -> Result<(PathBuf, usize, usize), String> ! fail String + io @ place owned
word_at : &str -> &str -> Option<usize> ! none @ text shared, name shared
whole_word : &str -> usize -> usize -> bool @ text shared, at shared, len shared
position_of : &str -> Result<(PathBuf, usize, usize), String> ! fail String @ place shared
offset_at : &str -> usize -> usize -> Option<usize> ! none + mut row + mut start + diverge @ text shared, line shared, column shared
raw_offset : &str -> &str -> usize -> usize ! mut seen + mut start + diverge @ raw shared, text shared, at shared
replaced : &str -> &[(usize, usize)] -> &str -> String ! mut from @ text shared, spans shared, wanted shared
publishes_name : &Path -> &str -> bool ! io @ path shared, name shared
importers : &Path -> &str -> Vec<PathBuf> ! io @ path shared, name shared
imports_from : &str -> &str -> &str -> bool @ line shared, stem shared, name shared
word_in : &str -> &str -> bool @ text shared, name shared
importer_edit : &Path -> &str -> &str -> Result<Option<Edit>, String> ! fail String + none + io + mut dotted + mut from + mut seen + mut start + diverge @ path shared, old shared, wanted owned
ident_of : &TokenKind -> Option<&str> ! none @ __vlt_a0 shared
on_import_line : &str -> usize -> bool @ text shared, at shared
reordered : &str -> &[String] -> Result<(Vec<Edit>, Certificate), String> ! fail String + io + mut k + mut seen + mut start + diverge @ file shared, names shared
slotted : &Path -> &str -> &str -> &[(String, voltaic_ast::Span)] -> &[String] -> Vec<(usize, usize)> -> Vec<String> -> Result<(Vec<(usize, usize)>, Vec<String>), String> ! fail String + mut seen + mut start + diverge @ path shared, raw shared, text shared, spans shared, names shared, slots owned, pieces owned
carried : &str -> bool -> usize -> usize @ raw shared, literate shared, start owned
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
hash vh1:ccdbb5564f5ef0beab6dd6ff8f21bf8bea68efcad89574740b8b0b4877a6f8e7 parse_refactor_args
hash vh1:553514e941f3c864b57220f20e93628d39c8ef3f454717fdaed99f28779cb2e3 Edit
hash vh1:7fc46723403070981d74ce944d55ffead6378ec42378216e35309bd6aa75eaa6 Certificate
hash vh1:e5ab98de47827a1f16a4b99e63a722593d11c97102f1a6da4e0feb095359ef85 refactor_command
hash vh1:6bc69c0892b128170b164f89e3854217e0a8445df3b40504b901a2489bb1149b refused
hash vh1:a5ea0f8587e11b19654c9fcce2b2e96c230a0f82d8e647152dda4d2ab9f68028 position_of
hash vh1:b9cb30b694747fcbc8130954ce3082a834298f1564346897cfcd134aabed68b1 offset_at
hash vh1:d45cc8e57fdcb78347a125d41c49af6769ad182ac6692d057a6423511d511447 raw_offset
hash vh1:74403ceef947ec6f6c8b5f2bcf09a4d25ef3ed246083e21901333e89537b8d31 replaced
hash vh1:eaa813cbbcbb42088f10636a518ca4665ec794d5293d9c26bc4f9a3961a99014 carried
