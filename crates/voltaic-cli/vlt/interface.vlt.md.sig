# voltaic 2 signature sidecar — generated, do not edit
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
