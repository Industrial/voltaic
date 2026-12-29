# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:326ae79e0ea331f6b6bfbf7032fb6eb38d1a962d0b75cc43769cdb79ec4b8555 it_command
hash vh1:eb61c866e31a0e91dcd23170f1eaebd788995e0ea030d61572fe247df3505585 splice
hash vh1:a314d5371b2f02b4e50845c55b1b1e6188eba947b1e80fe9af99a8042405dc9c string_edits
hash vh1:b0284feb08ae711d77d52e3228d04b917dc8faaa78dd98864f0fd5a5fcf321e8 named
hash vh1:319acc001c57038aa4647281907e2bbab8ea84b53dcc51018522412521e70e84 ends_line
hash vh1:eae4741b2252155bf7f91ac2856f4bb5571d3275cf21fb96f72d3782c4eb6bb8 opens_line
hash vh1:b9046c5cf45842165a1529ce5296ceb4424ffac81205c7bbda8daa14809d6599 opens
hash vh1:5e9c44ea627ecb97e50e80e336353eba150d1a784c3e8ba8ac828e10508a24c6 closes
hash vh1:48c172cd7b58bea2ead9d5864830eb3e10b9e05c0a481dc93161603b47452807 column
