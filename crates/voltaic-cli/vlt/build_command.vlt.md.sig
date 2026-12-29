# voltaic interface 1.0 — generated, do not edit
edition 4.0
build_command : &[String] -> Result<(), String> ! fail String + io + mut bound + mut i + mut input + mut json + mut kani + mut output + mut plain + mut refine + mut verifiable + diverge @ args shared
twin_clash : &Path -> &Path -> Result<(), String> ! fail String @ input shared, output shared
default_output : &Path -> PathBuf @ input owned
map_path : &Path -> PathBuf @ output shared
parse_build_args : &[String] -> Result<BuildArgs, String> ! fail String + mut bound + mut i + mut input + mut json + mut kani + mut output + mut plain + mut refine + mut verifiable + diverge @ args shared
BuildArgs.input field
BuildArgs.output field
BuildArgs.plain field
BuildArgs.verifiable field
BuildArgs.refine field
BuildArgs.kani field
BuildArgs.json field
BuildArgs.bound field
hash vh1:1816bbe9e907791bd48d8edaad9f9fd568c2214212e205ea4eb7516235e759a9 build_command
hash vh1:1aba6885f937c8a5e2594aa4c278b7d64a73f8fc4b26c76065d2bcccc42c2cfe BuildArgs
hash vh1:0f597db0afeda29f9cafcb8b3b1f6a4783172f8daeaf0732fdc05476cad305a1 twin_clash
hash vh1:cc9ee6e5bf680bd9d32c9faa4158374a8eee0f7efd47bf26298fae67f07c1c09 default_output
hash vh1:7d40bd1e7389e38377912093487bf8c790cb7ffaaedb427821a571fa56714186 map_path
hash vh1:284d046a954ba2e61b1a875df15030d7f1f1aeba72801bfbe19bcc215c9da3c4 parse_build_args
