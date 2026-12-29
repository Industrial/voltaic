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
hash vh1:3efe19a53163e9ae713f29da12517bf635257e0d199ab836ba777c9126ecf91d read_interface
hash vh1:869528660e311cb088ce50dd13ef4d886242c2493171c5227dfb67a42146b175 read_hashes
hash vh1:e2874d6d6227477d7cc6c25a533c7ef6cb18774df15c2155f0abf69487de70ef interface_set
