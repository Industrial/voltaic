# voltaic 2 signature sidecar — generated, do not edit
run : i32 ! io + mut at + mut failed + mut written + diverge
arguments : Option<(PathBuf, PathBuf)> ! none + io
report : &Compiled -> () ! io @ compiled shared
tidy : &Path -> () ! io @ dir shared
walk : &Path -> &Path -> Vec<(PathBuf, PathBuf)> ! io + mut at + diverge @ src shared, out shared
