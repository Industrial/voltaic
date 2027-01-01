# voltaic interface 1.0 — generated, do not edit
edition 4.0
build_command : &[String] -> Result<(), String> ! fail String + io + mut bound + mut i + mut input + mut json + mut kani + mut output + mut plain + mut refine + mut refused + mut verifiable + diverge @ args shared
twin_clash : &Path -> &Path -> Result<(), String> ! fail String @ input shared, output shared
default_output : &Path -> PathBuf @ input owned
map_path : &Path -> PathBuf @ output shared
parse_build_args : &[String] -> Result<BuildArgs, String> ! fail String + mut bound + mut i + mut input + mut json + mut kani + mut output + mut plain + mut refine + mut refused + mut verifiable + diverge @ args shared
BuildArgs.input field
BuildArgs.output field
BuildArgs.plain field
BuildArgs.verifiable field
BuildArgs.refine field
BuildArgs.kani field
BuildArgs.json field
BuildArgs.bound field
hash vh1:ac689a9ba5bb901af3bbb0a46e3348fb44ebccc38366cff081f52ae094ac33a8 build_command
hash vh1:1aba6885f937c8a5e2594aa4c278b7d64a73f8fc4b26c76065d2bcccc42c2cfe BuildArgs
hash vh1:584eae9ade4ade274b400281408598a201291ab086314b7efd8dd949b3c63c72 twin_clash
hash vh1:2ce0a5f710b12158cb6ca27bed21fee442795ae0b92ca8a63148c3f0d0e1761d default_output
hash vh1:7d40bd1e7389e38377912093487bf8c790cb7ffaaedb427821a571fa56714186 map_path
hash vh1:95a5cca670d48280247b707b1487d7310eebc141388d21a69ecec29083e33836 parse_build_args
