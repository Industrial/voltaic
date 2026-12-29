# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:a8a7d03a547b626de9a83b423eea3b4ef21d33c277d97bb3b1648f9c685e9b1b is_literate
hash vh1:264901664a3918bb434c64261150a4558b5c87f1c0915b727f168067cc284766 is_voltaic
hash vh1:14f83e65d8444337289bdd625869546dadbc11a31750b5dfdb107e71ba80fee8 is_sidecar
hash vh1:4f1500c26f0087d4ac10f5e4c8a0a338561b706f379caea9bd38e0ef9a5a01a4 sidecar_stem
hash vh1:f306e187c003e4ef5d67103bc556bf3e463f76c751b7a8dae8f6451c2d1f9da7 source_stem
hash vh1:93fb22d2886cacb2751488f5ac7bf9e28ce3a805799195d341dc7ba95b143c07 replace_suffix
hash vh1:7e43a70fabddd12b0c376f49c93e6933a710f289f35b0c6229f5dd8b12e14b5f literate_twin
hash vh1:cb2da5e5ec73a341298931e7abfc5b78d022677d41fd803a63ae6b5a39031959 clash
hash vh1:f86bcc5bdec9b77c2142f1252efc15436d47735d75c70c351c9c40c32c718588 voltaic_text
hash vh1:9971b4fdc49a2bdf272892c988264aacfa70fa3ee363dfdb84c68fc2a50ac141 translate
hash vh1:24361111f3337e909354419ae39b964b120023273f5ca8136df65d3246cbf92c code_blocks
