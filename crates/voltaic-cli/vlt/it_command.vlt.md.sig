# voltaic 2 signature sidecar — generated, do not edit
it_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut at + mut captured + mut changed + mut depth + mut eq + mut h + mut i + mut j + mut k + mut moved + mut run + mut seen + diverge @ files shared, dry_run shared
it_one : &PathBuf -> &str -> bool -> Result<(usize, Vec<String>), String> ! fail String + mut at + mut captured + mut depth + mut eq + mut h + mut i + mut j + mut k + mut seen + diverge @ path shared, source shared, dry_run shared
gated : &std::path::Path -> &str -> &[Equation] -> &[usize] -> Result<String, String> ! fail String + mut at @ path shared, source shared, found shared, allowed shared
splice : &str -> &[(usize, usize, String)] -> String ! mut at @ source shared, edits shared
equations : &str -> Vec<Equation> ! mut at + mut captured + mut depth + mut eq + mut h + mut i + mut j + mut k + mut seen + diverge @ source shared
head_at : &[Token] -> usize -> usize ! mut h + diverge @ tokens shared, i shared
string_edits : &str -> usize -> usize -> Vec<(usize, usize, String)> ! mut at + diverge @ source shared, from shared, to shared
named : &Token -> bool @ token shared
has_self : &[Token] -> usize -> usize -> bool ! mut j + diverge @ tokens shared, from shared, to shared
structural : &Token -> bool @ token shared
ends_line : &Token -> bool @ token owned
opens_line : &[Token] -> usize -> bool @ tokens shared, i shared
opens : &Token -> bool @ token shared
closes : &Token -> bool @ token shared
column : &str -> usize -> usize @ source shared, at owned
Equation.name field
Equation.edits field
Equation.captured field
