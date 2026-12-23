# voltaic 2 signature sidecar — generated, do not edit
is_literate : &Path -> bool @ path shared
is_voltaic : &Path -> bool @ path shared
is_sidecar : &Path -> bool @ path shared
sidecar_stem : &str -> String @ name shared
source_stem : &Path -> Option<String> ! none @ path shared
replace_suffix : &Path -> &str -> PathBuf @ path shared, ext owned
literate_twin : &Path -> Option<PathBuf> ! none @ path shared
clash : &Path -> Option<String> ! none @ path shared
voltaic_text : &Path -> String -> String ! mut end + mut first + mut i + mut k + mut last + mut open + diverge @ path shared, text owned
translate : &str -> String ! mut end + mut first + mut i + mut k + mut last + mut open + diverge @ text shared
code_blocks : &str -> Vec<(usize, usize)> ! mut i + mut open + diverge @ text shared
roles_of : &[&str] -> Vec<Role> ! mut open @ lines shared
inside : bool -> Role -> Role @ counted shared, role owned
fence_of : &str -> usize -> Option<(char, usize, String)> ! none @ trimmed shared, indent shared
closes : &str -> char -> usize -> bool @ trimmed shared, mark shared, least shared
counts : &str -> bool @ info shared
run_end : &[Role] -> usize -> usize ! mut end + diverge @ roles shared, start shared
marker_for : &[&str] -> &[Role] -> usize -> usize -> &str ! mut k + diverge @ lines shared, roles shared, start shared, end shared
opens_with_item : &[&str] -> &[Role] -> usize -> bool ! mut k + diverge @ lines shared, roles shared, start shared
documentable : &str -> bool @ line shared
prose_run : &[&str] -> &[Role] -> usize -> usize -> &str -> Vec<String> ! mut first + mut k + mut last + diverge @ lines shared, roles shared, start shared, end shared, marker shared
flush : Vec<String> -> Vec<String> ! diverge @ run shared
commented : &str -> &str -> bool -> String @ marker shared, line shared, bare shared
