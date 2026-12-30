# voltaic interface 1.0 — generated, do not edit
edition 4.0
lock_root : &Path -> Option<PathBuf> ! none + mut climbed + mut here + diverge @ from shared
target_dir : &Path -> PathBuf ! io @ root shared
sigs_dir : &Path -> PathBuf ! io @ root shared
sig_file : &str -> &str -> String @ name shared, version shared
locked_packages : &str -> Vec<Locked> ! mut last + mut listing @ text shared
unquoted : &str -> String @ line shared
drop : NamedCrates -> () @ it unique
enter : Vec<String> -> NamedCrates @ names owned
direct_dependencies : &Path -> Vec<String> ! io + mut climbed + mut here + mut last + mut listing + mut section + diverge @ from shared
manifest_dependencies : &Path -> Vec<String> ! io + mut climbed + mut here + mut listing + mut section + diverge @ from shared
manifest_names : &Path -> &str -> Vec<String> ! io + mut listing + mut section + diverge @ dir shared, text shared
is_dependency_section : &str -> bool @ section shared
dependency_table : &str -> Option<String> ! none @ section shared
members_in : &Path -> &str -> Vec<String> ! io + mut section + diverge @ dir shared, line shared
member_name : &Path -> String ! io + mut section @ dir shared
dependency_signatures : &Program -> &Path -> Declarations ! io + mut ? + mut climbed + mut here + mut kept + mut last + mut listing + diverge @ program shared, from shared
drop : StdHidden -> () @ it unique
enter : StdHidden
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
NamedCrates.previous field
NamedCrates.drop method
NamedCrates.enter method
StdHidden.previous field
StdHidden.drop method
StdHidden.enter method
instance Drop NamedCrates
instance Drop StdHidden
hash vh1:1affc009fd00e1c9f5fe7c3dcc401c89ca2253eadc93b17e10ebf2c9844a960f RUSTDOC_FORMAT
hash vh1:f157b113045b172124e603703b953e18149befb9f3a1fd8b0056b14f604225e5 Locked
hash vh1:5a6a43e698ebcada7dd0faacfc5be814751680451035967f2329aeeabf24f311 lock_root
hash vh1:c23538821c06d1d2f989b47f77c966dd0d250b38752d2d6311c9479623d9f9df target_dir
hash vh1:63c06e9f0978d238cc423afb87ddc5109090522751b59cc8f0160d911a986aca sigs_dir
hash vh1:7527a461d2b671b74b6a2aeb04c8a32f67da6b23f5c290df14c93e758868cb2f sig_file
hash vh1:f0d765cc7de634f0c87e4174ee00f746d5d00fbf2082a6f4a66a541f182653ea locked_packages
hash vh1:04596c6df17396d2051956bdcac23ba45d399881dab78a3dd835eee498ff6824 NamedCrates
hash vh1:df27380b1aef557996ce0da41adccf83ba419888e59b46e9db78833ec5dacbf2 NamedCrates::enter
hash vh1:6db6ea4ec22d3310e871a8315ba3dd90da293fc038af90205b59f353f89383ec direct_dependencies
hash vh1:d8b49cc7b9f6e0f6de59240f4e27537e1b5e58641d79a6e5bbca48e5ca4791e8 manifest_dependencies
hash vh1:54693639c70c0addbe18cb91ef1b987b616147fccb6f6a89d282906cce018560 dependency_signatures
hash vh1:f054b8286ce41bd4a1da12b7c08a109c27711025bc95cacab4dcac10bed86744 StdHidden
hash vh1:717ee196b9b7a05f2cda4b34bff7184603e41d0bf50a9d50d21f3a3fb18e3ae6 StdHidden::enter
hash vh1:53b9389248a0d201fea47558cb29c8ba594ed82b9fe2e719b69220969adeacab implements_of
hash vh1:37105c1722ea51623fe2c1b82088a42adaeba2073bcfa564cb4fbc5d0d97d86d std_sig_files
hash vh1:a41b9546c79cc0388d89363150e9a2dc3ca42f072aff45842408c73ce1c27b32 conversions_of
hash vh1:0fbf3f1d8048728dc70d98d232abe38d88fe9f304e2df3930061e553982fe56e imported_paths
hash vh1:f66e83b66687d794a28a98d3fc11920d4adf2d9272985f3c1a75748c57c6df75 local_text
hash vh1:90309137764cbe192f25e4c1173aaa3186701e5a4536d77fcdc93b9eed8537ed type_variables_of
