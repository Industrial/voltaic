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
hash vh1:d7cab937243ed754d7b858980bcec787fb0cb77034b31e325775716d77453884 build_command
hash vh1:1aba6885f937c8a5e2594aa4c278b7d64a73f8fc4b26c76065d2bcccc42c2cfe BuildArgs
hash vh1:caee31977bcece4a2073c24b4422e91c07df31736f2c602ab452877646bc48b6 twin_clash
hash vh1:63ded8e432181fa3cd25639e5df15049f8128e7cda7a43210c9d05fb7d01f12f default_output
hash vh1:a8a0f42be148d0f4da1d405a3f06d46c5835258d1a051e209362078fe03eb443 map_path
hash vh1:73727655299b04a2741e1603da507fb5cf9959aa028ac1fba5060e0d836e0dc7 parse_build_args
