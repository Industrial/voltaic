# voltaic 2 signature sidecar — generated, do not edit
lock_root : &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ from shared
target_dir : &Path -> PathBuf ! io @ root shared
sigs_dir : &Path -> PathBuf ! io @ root shared
sig_file : &str -> &str -> String @ name shared, version shared
locked_packages : &str -> Vec<Locked> ! mut last + mut listing @ text shared
unquoted : &str -> String @ line shared
direct_dependencies : &Path -> Vec<String> ! io + mut climbed + mut here + mut last + mut listing + mut section + diverge @ from shared
manifest_dependencies : &Path -> Vec<String> ! io + mut climbed + mut here + mut listing + mut section + diverge @ from shared
manifest_names : &Path -> &str -> Vec<String> ! io + mut listing + mut section + diverge @ dir shared, text shared
is_dependency_section : &str -> bool @ section shared
dependency_table : &str -> Option<String> ! none @ section shared
members_in : &Path -> &str -> Vec<String> ! io + mut section + diverge @ dir shared, line shared
member_name : &Path -> String ! io + mut section @ dir shared
dependency_signatures : &Program -> &Path -> Declarations ! io + mut ? + mut climbed + mut here + mut kept + mut last + mut listing + diverge @ program shared, from shared
enter : StdHidden
drop : StdHidden -> () @ it unique
implements_of : &str -> &str -> Vec<(String, String)> @ text shared, head owned
localised : &[(String, String)] -> &[(String, String)] -> Vec<(String, String)> @ rows shared, imports owned
relevant : &voltaic_lattice::Sidecar -> &std::collections::BTreeSet<String> -> voltaic_lattice::Sidecar ! mut kept @ whole shared, words shared
wanted : &str -> &std::collections::BTreeSet<String> -> bool @ name shared, words shared
words_of : &str -> std::collections::BTreeSet<String> @ text shared
is_word_char : char -> bool @ c shared
std_sig_files : &Path -> Vec<PathBuf> ! io @ dir shared
is_std_sig : &Path -> &str -> bool @ path shared, suffix shared
std_sidecar : &Path -> &str -> (voltaic_lattice::Sidecar, Vec<(String, String)>) ! io + mut ? @ path shared, text owned
qualified : &str -> &str -> String @ head shared, name shared
conversions_of : &str -> &str -> &[(String, String)] -> Vec<(String, String)> @ text shared, head shared, imports shared
absorb : &mut Declarations -> &str -> &voltaic_lattice::Sidecar -> &[(String, String)] -> () @ known shared, head shared, sidecar shared, imports owned
called : &str -> String @ name shared
imported_paths : &Program -> Vec<(String, String)> @ program shared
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
Locked.local field
Package.name field
Package.version field
Package.sourced field
Package.dependencies field
StdHidden.previous field
StdHidden.enter method
StdHidden.drop method
