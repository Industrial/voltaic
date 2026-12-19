# voltaic 2 signature sidecar — generated, do not edit
lock_root : &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ from shared
sigs_dir : &Path -> PathBuf @ root shared
sig_file : &str -> &str -> String @ name shared, version shared
locked_packages : &str -> Vec<Locked> ! mut last + mut listing @ text shared
unquoted : &str -> String @ line shared
dependency_signatures : &Program -> &Path -> Declarations ! io + mut climbed + mut here + mut last + mut listing + diverge @ program shared, from shared
conversions_of : &str -> &str -> &[(String, String)] -> Vec<(String, String)> @ text shared, head shared, imports shared
absorb : &mut Declarations -> &str -> &voltaic_lattice::Sidecar -> &[(String, String)] -> () @ known shared, head shared, sidecar shared, imports owned
imported_paths : &Program -> Vec<(String, String)> ! none @ program shared
one_import : &str -> Option<&str> -> Option<(String, String)> ! none @ written owned, alias shared
local_text : &str -> &[(String, String)] -> String @ text shared, imports shared
local_name : &str -> &[(String, String)] -> String @ word shared, imports shared
path_char : char -> bool @ c shared
type_variables_of : &str -> Vec<String> @ text shared
is_variable : &str -> bool @ word shared
RUSTDOC_FORMAT : u32
Locked.name field
Locked.version field
Locked.direct field
Package.name field
Package.version field
Package.sourced field
Package.dependencies field
