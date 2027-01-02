# voltaic interface 1.0 — generated, do not edit
edition 4.0
build_command : &[String] -> Result<(), String> ! fail String + io + mut parsed @ args shared
twin_clash : &Path -> &Path -> Result<(), String> ! fail String @ input shared, output shared
default_output : &Path -> PathBuf @ input owned
map_path : &Path -> PathBuf @ output shared
parse_build_args : &[String] -> Result<BuildArgs, String> ! fail String + mut parsed @ args shared
build_args_from : &[String] -> Option<PathBuf> -> Option<PathBuf> -> &mut BuildArgs -> Result<(Option<PathBuf>, Option<PathBuf>), String> ! fail String + mut parsed @ args shared, input owned, output owned, parsed owned
BuildArgs.input field
BuildArgs.output field
BuildArgs.plain field
BuildArgs.verifiable field
BuildArgs.refine field
BuildArgs.kani field
BuildArgs.json field
BuildArgs.bound field
hash vh1:9a82da11096d4fcb913f0f16cea47d51daabe6c0d71b5f63358a5ef833a9c351 build_command
hash vh1:1aba6885f937c8a5e2594aa4c278b7d64a73f8fc4b26c76065d2bcccc42c2cfe BuildArgs
hash vh1:584eae9ade4ade274b400281408598a201291ab086314b7efd8dd949b3c63c72 twin_clash
hash vh1:2ce0a5f710b12158cb6ca27bed21fee442795ae0b92ca8a63148c3f0d0e1761d default_output
hash vh1:7d40bd1e7389e38377912093487bf8c790cb7ffaaedb427821a571fa56714186 map_path
hash vh1:9308d3fbefd82d1ddeff08ccad06392f6f8f59c822a5203ca671e9c5f8e5543c parse_build_args
