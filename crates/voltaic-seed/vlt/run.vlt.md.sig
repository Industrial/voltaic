# voltaic interface 1.0 — generated, do not edit
edition 4.0
run : i32 ! io + mut at + mut failed + mut written + diverge
arguments : Option<(PathBuf, PathBuf)> ! none + io
report : &Compiled -> () ! io @ compiled shared
tidy : &Path -> () ! io @ dir shared
walk : &Path -> &Path -> Vec<(PathBuf, PathBuf)> ! io + mut at + diverge @ src shared, out shared
hash vh1:d5155bdb3f04ec3e40a3c4e3491ba2f23ac40e0ad93c76980bde2f9e0abbf707 run
hash vh1:47bd9a02a95e26d7476aebe7a38f90b0b0506a783dbdcade129deb2369ee1f7d arguments
hash vh1:5b641560df98d11dd70c97a765f1a17218b1fd07d5c24b01791976e8e27be1c0 report
hash vh1:0f15f3d9b836a6c78e90d821b7f9e6295c14e28fb1c6bbb4213e87e695b7c16e tidy
hash vh1:945212bc334b1a54255935401083e1d05869a4e937f100dcb8c39078884f5733 walk
