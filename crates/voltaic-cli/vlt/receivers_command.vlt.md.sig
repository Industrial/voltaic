# voltaic interface 1.0 — generated, do not edit
edition 4.0
receivers_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut at + mut by_ref + mut c + mut changed + mut chosen + mut colon + mut count + mut depth + mut e + mut f + mut g + mut h + mut i + mut in_class + mut item + mut j + mut k + mut level + mut moved + mut n + mut plain_field + mut recv + mut run + mut selfs + mut start + mut top + diverge @ files shared, dry_run shared
receivers_one : &PathBuf -> &str -> bool -> Result<(usize, Vec<String>), String> ! fail String + io + mut at + mut by_ref + mut c + mut chosen + mut colon + mut count + mut depth + mut e + mut f + mut g + mut h + mut i + mut in_class + mut item + mut j + mut k + mut level + mut n + mut plain_field + mut recv + mut selfs + mut start + mut top + diverge @ path shared, source shared, dry_run shared
remaining : &PathBuf -> bool -> Result<usize, String> ! fail String + io + mut c + mut colon + mut depth + mut e + mut i + mut in_class + diverge @ path shared, dry_run shared
classes_pass : &PathBuf -> &str -> bool -> bool -> Result<(usize, String), String> ! fail String + mut c + mut colon + mut depth + mut e + mut i + mut in_class + diverge @ path shared, source shared, dry_run shared, wide shared
class_edits : &str -> bool -> Vec<(usize, usize, String)> ! mut c + mut colon + mut depth + mut e + mut i + mut in_class + diverge @ source shared, wide shared
receivers_data : &PathBuf -> &str -> bool -> Result<(usize, Vec<String>), String> ! fail String + mut at + mut by_ref + mut c + mut chosen + mut colon + mut count + mut depth + mut e + mut f + mut g + mut h + mut i + mut item + mut j + mut k + mut level + mut n + mut plain_field + mut recv + mut selfs + mut start + mut top + diverge @ path shared, source shared, dry_run shared
gated : &std::path::Path -> &str -> &[(usize, usize, String)] -> Result<String, String> ! fail String @ path shared, source shared, edits shared
pieces : &str -> Vec<Piece> ! mut by_ref + mut c + mut colon + mut depth + mut e + mut f + mut g + mut h + mut i + mut item + mut j + mut k + mut level + mut n + mut plain_field + mut recv + mut selfs + mut start + mut top + diverge @ source shared
signature : &[Token] -> usize -> usize -> Option<Sig> ! none + mut by_ref + mut c + mut colon + mut depth + mut j + mut level + mut n + mut recv + mut selfs + mut start + diverge @ tokens shared, from shared, to owned
refused : &str -> String -> Piece @ name shared, why owned
piece : &str -> &[Token] -> usize -> usize -> &Sig -> Piece ! mut f + mut g + mut h + mut item + mut k + mut plain_field + mut top + diverge @ source owned, tokens owned, from owned, to shared, sig owned
equals : &[Token] -> usize -> usize @ tokens shared, from shared
nesting : &[Token] -> i32 @ tokens shared
depth_step : &Token -> i32 @ token shared
ident_is : &Token -> &str -> bool @ token shared, text shared
units : &[Token] -> usize -> usize -> Vec<(usize, usize)> ! mut depth + mut end + mut j + diverge @ tokens shared, from shared, to shared
body_end : &[usize] -> usize -> usize -> usize @ heads shared, at shared, region owned
bound_elsewhere : &[Token] -> usize -> usize -> &str -> usize -> bool @ tokens shared, from shared, to shared, word shared, skip shared
method_next : &[Token] -> usize -> bool @ tokens shared, at shared
ref_piece : &str -> &[Token] -> &Sig -> &[usize] -> usize -> Piece @ source shared, tokens shared, sig shared, heads shared, region shared
ref_head : &str -> &[Token] -> &Sig -> &[usize] -> usize -> usize -> Result<(Vec<(usize, usize, String)>, Vec<(usize, usize, String)>), String> ! fail String + mut depth + mut end + mut j + mut used + diverge @ source shared, tokens shared, sig shared, heads shared, region shared, at shared
receiver_named : &[Token] -> (usize, usize) -> bool -> bool @ tokens shared, u shared, blank shared
line_start : &str -> usize -> usize @ source shared, at shared
owned_piece : &str -> &[Token] -> usize -> &Sig -> &[usize] -> usize -> Piece ! mut f + mut g + mut h + mut item + mut plain_field + mut top + diverge @ source shared, tokens shared, from shared, sig shared, heads shared, region shared
owned_head : &str -> &[Token] -> &Sig -> &[usize] -> usize -> usize -> usize -> &str -> &[String] -> Result<Vec<(usize, usize, String)>, String> ! fail String + mut depth + mut end + mut j + diverge @ source shared, tokens shared, sig shared, heads shared, region shared, at shared, begin shared, ty shared, fields shared
hides : &[Token] -> usize -> usize -> &[String] -> bool @ tokens shared, from shared, to shared, fields shared
field_named : &Token -> &[String] -> bool @ token shared, fields shared
Piece.name field
Piece.short field
Piece.plain field
Piece.why field
Sig.name field
Sig.public field
Sig.chunks field
Sig.recv field
Sig.by_ref field
Sig.odd field
hash vh1:104482bc3bae37ea7c82a72ed32e8b1a9c36116e17cb643231993e6e6a046ea3 receivers_command
hash vh1:db32c2fbb989333e98b5af52a2c77e49ec259729dd6162a321ab59f1b7b33254 ident_is
