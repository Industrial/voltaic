# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
instance Drop StdHidden
hash vh1:1affc009fd00e1c9f5fe7c3dcc401c89ca2253eadc93b17e10ebf2c9844a960f RUSTDOC_FORMAT
hash vh1:f157b113045b172124e603703b953e18149befb9f3a1fd8b0056b14f604225e5 Locked
hash vh1:4f4a328c8f25db80c48e822c46d90c429de2650380733b9319d3b81613139e98 lock_root
hash vh1:0ec1fb3c6e87f47e201d5daadca2600a47da7defc61d7e99210f6c7daa661ef9 target_dir
hash vh1:169a4209dc89bccc7712f39fd5b25334278c4e11990d58bc9118ce47885a688b sigs_dir
hash vh1:7527a461d2b671b74b6a2aeb04c8a32f67da6b23f5c290df14c93e758868cb2f sig_file
hash vh1:f0d765cc7de634f0c87e4174ee00f746d5d00fbf2082a6f4a66a541f182653ea locked_packages
hash vh1:378f43a8e6ed50c645b34ad6f58719a2b6922f2d53229f392ebda9f7c285d347 direct_dependencies
hash vh1:0b780c5131a1428495701d6eb53e63e6f0bbd7c8d128d61fd278baa84c891ba2 manifest_dependencies
hash vh1:8df94e6f11b5126889d8b6222db57106fd45d11dfa3e521b35ff33b2aeedaeb0 dependency_signatures
hash vh1:f054b8286ce41bd4a1da12b7c08a109c27711025bc95cacab4dcac10bed86744 StdHidden
hash vh1:717ee196b9b7a05f2cda4b34bff7184603e41d0bf50a9d50d21f3a3fb18e3ae6 StdHidden::enter
hash vh1:53b9389248a0d201fea47558cb29c8ba594ed82b9fe2e719b69220969adeacab implements_of
hash vh1:7aa370db4e02c7386e8213815693ef2c58eb91afa7270b011374f8bff6723df4 std_sig_files
hash vh1:7beb6d9da8b609e36be56d0142477ca180af5916e3bf5d2b5ec74096d28ef439 conversions_of
hash vh1:5ef2a3e4f38e452598c9448ac968e215916fefe715bfe0c1ca261a19825de708 imported_paths
hash vh1:68c9da7a06b170ee90a5b5a424cbfb636e699d398dd3b4f672157bf03b9dc8f7 local_text
hash vh1:90309137764cbe192f25e4c1173aaa3186701e5a4536d77fcdc93b9eed8537ed type_variables_of
