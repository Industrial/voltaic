# voltaic 2 signature sidecar — generated, do not edit
is_literate : &Path -> bool @ path owned
is_voltaic : &Path -> bool @ path owned
is_sidecar : &Path -> bool @ path owned
sidecar_stem : &str -> String @ name owned
source_stem : &Path -> Option<String> ! none @ path owned
replace_suffix : &Path -> &str -> PathBuf @ path owned, ext owned
literate_twin : &Path -> Option<PathBuf> ! none @ path owned
clash : &Path -> Option<String> ! none @ path owned
voltaic_text : &Path -> String -> String @ path owned, text owned
translate : &str -> String @ text owned
code_blocks : &str -> Vec<(usize, usize)> @ text owned
