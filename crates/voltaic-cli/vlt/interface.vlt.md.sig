# voltaic interface 1.0 — generated, do not edit
edition 4.0
read_interface : &str -> Interface ! none + mut found @ text owned
version_of : &str -> Option<(u32, u32)> ! none @ header shared
number_of : &str -> Option<u32> ! none @ text shared
count_of : &str -> Option<usize> ! none @ text shared
extra_line : &mut Interface -> &str -> () ! mut found @ found unique, line shared
read_hashes : &str -> Vec<(String, String)> @ text shared
interface_set : &Path -> Result<Vec<(String, Interface)>, String> ! fail String + io + mut found + mut read + diverge @ root shared
walk : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, found shared
Interface.version field
Interface.edition field
Interface.sidecar field
Interface.variants field
Interface.instances field
Interface.macros field
Interface.templates field
Interface.hashes field
hash vh1:494ba4d4456bdde26b2b4135d2319a6580518bc4f7d779627baa9aa4fcff3479 Interface
hash vh1:be6a05cef6147ac820240fc02db86ddc0b763c3254b59b466136be4fbd4cc71d read_interface
hash vh1:869528660e311cb088ce50dd13ef4d886242c2493171c5227dfb67a42146b175 read_hashes
hash vh1:e1f897d39eba0a04704c0ddf0a6ba30c10de0368c5317c39a08c7eb0a2420ad7 interface_set
